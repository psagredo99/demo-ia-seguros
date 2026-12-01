@IsTest
private class ResumenAseguradoControllerTest {
    private static final String PERMSET_CONSULTA = 'Seguros_Consulta';

    /** Usuario con Seguros_Consulta (solo lectura). */
    private static User crearUsuario(String alias, Set<String> permissionSets) {
        Profile perfil = [SELECT Id FROM Profile WHERE Name IN ('Minimum Access - Salesforce', 'Standard User') ORDER BY Name DESC LIMIT 1];
        User usuario = new User(
            Alias = alias, Username = alias + System.currentTimeMillis() + '@test.seguros.demo',
            Email = alias + '@test.seguros.demo', LastName = alias, ProfileId = perfil.Id,
            TimeZoneSidKey = 'Europe/Madrid', LocaleSidKey = 'es_ES', EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'es'
        );
        insert usuario;
        List<PermissionSetAssignment> asignaciones = new List<PermissionSetAssignment>();
        for (PermissionSet ps : [SELECT Id FROM PermissionSet WHERE Name IN :permissionSets]) {
            asignaciones.add(new PermissionSetAssignment(AssigneeId = usuario.Id, PermissionSetId = ps.Id));
        }
        insert asignaciones;
        return usuario;
    }

    /** Permission set con los permisos de Seguros_Consulta salvo Accion_Comercial__c. */
    private static void crearPermissionSetSinAcciones() {
        PermissionSet origen = [SELECT Id FROM PermissionSet WHERE Name = :PERMSET_CONSULTA LIMIT 1];
        PermissionSet nuevo = new PermissionSet(Name = 'Test_Sin_Acciones', Label = 'Test sin acciones');
        insert nuevo;
        List<ObjectPermissions> objetos = new List<ObjectPermissions>();
        for (ObjectPermissions op : [
            SELECT SobjectType, PermissionsRead FROM ObjectPermissions
            WHERE ParentId = :origen.Id AND SobjectType != 'Accion_Comercial__c'
        ]) {
            objetos.add(new ObjectPermissions(ParentId = nuevo.Id, SobjectType = op.SobjectType, PermissionsRead = op.PermissionsRead));
        }
        insert objetos;
        List<FieldPermissions> campos = new List<FieldPermissions>();
        for (FieldPermissions fp : [
            SELECT SobjectType, Field, PermissionsRead FROM FieldPermissions
            WHERE ParentId = :origen.Id AND SobjectType != 'Accion_Comercial__c'
        ]) {
            campos.add(new FieldPermissions(ParentId = nuevo.Id, SobjectType = fp.SobjectType, Field = fp.Field, PermissionsRead = fp.PermissionsRead, PermissionsEdit = false));
        }
        insert campos;
    }

    private static Account asegurado() {
        return [SELECT Id FROM Account LIMIT 1];
    }

    @TestSetup
    static void datos() {
        Account asegurado = TestDataFactory.crearAsegurado();
        List<Poliza__c> polizas = TestDataFactory.construirPolizas(2, asegurado.Id, 'Hogar', 60);
        insert polizas;
        insert TestDataFactory.construirSiniestro(polizas[0].Id, 1000);
    }

    @IsTest
    static void sinAccionesDevuelveCeroYNulo() {
        Test.startTest();
        ResumenAseguradoController.Resumen r = ResumenAseguradoController.getResumen(asegurado().Id);
        Test.stopTest();

        Assert.areEqual(0, r.accionesAbiertas, 'Sin acciones el contador debe ser 0');
        Assert.isNull(r.proximaAccion, 'Sin acciones no hay proxima accion');
        Assert.areEqual(2, r.polizas.size(), 'Debe seguir devolviendo las polizas en vigor');
        Assert.areEqual(1, r.siniestros.size(), 'Debe seguir devolviendo los siniestros abiertos');
    }

    @IsTest
    static void cuentaSoloAbiertasYDevuelveLaQueVenceAntes() {
        Account a = asegurado();
        Poliza__c poliza = [SELECT Id, Name FROM Poliza__c LIMIT 1];
        List<Accion_Comercial__c> acciones = new List<Accion_Comercial__c>();
        acciones.addAll(TestDataFactory.construirAcciones(1, a.Id, poliza.Id, 'Retencion', AccionComercialEstado.OFERTADO, Date.today().addDays(30)));
        acciones.addAll(TestDataFactory.construirAcciones(1, a.Id, poliza.Id, 'Renovacion', AccionComercialEstado.NO_CONTACTADO, Date.today().addDays(10)));
        acciones.addAll(TestDataFactory.construirAcciones(1, a.Id, null, 'Fidelizacion', AccionComercialEstado.OFERTADO, null));
        // Cerradas: no cuentan aunque venzan antes
        acciones.addAll(TestDataFactory.construirAcciones(1, a.Id, poliza.Id, 'Fidelizacion', AccionComercialEstado.CADUCADO, Date.today().addDays(1)));
        acciones.addAll(TestDataFactory.construirAcciones(1, a.Id, poliza.Id, 'Fidelizacion', AccionComercialEstado.NO_APLICA, Date.today().addDays(2)));
        List<Accion_Comercial__c> contactada = TestDataFactory.construirAcciones(1, a.Id, poliza.Id, 'Fidelizacion', AccionComercialEstado.CONTACTADO, Date.today().addDays(3));
        contactada[0].Resultado__c = 'Interesado'; // la regla ResultadoSiContactado lo exige
        acciones.addAll(contactada);
        insert acciones;

        Test.startTest();
        ResumenAseguradoController.Resumen r = ResumenAseguradoController.getResumen(a.Id);
        Test.stopTest();

        Assert.areEqual(3, r.accionesAbiertas, 'Solo cuentan Ofertado y No contactado');
        Assert.isNotNull(r.proximaAccion, 'Debe haber proxima accion');
        Assert.areEqual('Renovación', r.proximaAccion.Tipologia__c, 'La tipologia llega con etiqueta (toLabel)');
        Assert.areEqual(Date.today().addDays(10), r.proximaAccion.FinVigencia__c, 'Debe ser la que vence antes entre las abiertas');
        Assert.areEqual(poliza.Name, r.proximaAccion.Poliza__r.Name, 'Debe traer el nombre de la poliza');
    }

    @IsTest
    static void sinFinVigenciaVaAlFinal() {
        Account a = asegurado();
        List<Accion_Comercial__c> acciones = TestDataFactory.construirAcciones(1, a.Id, null, 'Fidelizacion', AccionComercialEstado.OFERTADO, null);
        acciones.addAll(TestDataFactory.construirAcciones(1, a.Id, null, 'VentaCruzada', AccionComercialEstado.OFERTADO, Date.today().addDays(90)));
        insert acciones;

        Test.startTest();
        ResumenAseguradoController.Resumen r = ResumenAseguradoController.getResumen(a.Id);
        Test.stopTest();

        Assert.areEqual(2, r.accionesAbiertas, 'Ambas estan abiertas');
        Assert.areEqual('Venta cruzada', r.proximaAccion.Tipologia__c, 'La accion con fecha va antes que la que no tiene');
    }

    @IsTest
    static void soloAccionesCerradasDejaLaSeccionVacia() {
        Account a = asegurado();
        insert TestDataFactory.construirAcciones(2, a.Id, null, 'Retencion', AccionComercialEstado.CADUCADO, Date.today());

        Test.startTest();
        ResumenAseguradoController.Resumen r = ResumenAseguradoController.getResumen(a.Id);
        Test.stopTest();

        Assert.areEqual(0, r.accionesAbiertas, 'Las cerradas no cuentan');
        Assert.isNull(r.proximaAccion, 'Sin abiertas no hay proxima accion');
    }

    @IsTest
    static void ignoraAccionesDeOtroAsegurado() {
        Account otro = TestDataFactory.crearAsegurado();
        insert TestDataFactory.construirAcciones(2, otro.Id, null, 'Retencion', AccionComercialEstado.OFERTADO, Date.today());

        Test.startTest();
        ResumenAseguradoController.Resumen r = ResumenAseguradoController.getResumen(asegurado().Id);
        Test.stopTest();

        Assert.areEqual(0, r.accionesAbiertas, 'Las acciones de otro asegurado no cuentan');
        Assert.isNull(r.proximaAccion, 'No debe devolver acciones de otro asegurado');
    }

    @IsTest
    static void masivo251Acciones() {
        Account a = asegurado();
        List<Accion_Comercial__c> acciones = TestDataFactory.construirAcciones(251, a.Id, null, 'Renovacion', AccionComercialEstado.OFERTADO, Date.today().addDays(20));
        acciones.addAll(TestDataFactory.construirAcciones(5, a.Id, null, 'Retencion', AccionComercialEstado.CADUCADO, Date.today().addDays(1)));
        insert acciones;

        Test.startTest();
        ResumenAseguradoController.Resumen r = ResumenAseguradoController.getResumen(a.Id);
        Test.stopTest();

        Assert.areEqual(251, r.accionesAbiertas, 'Debe contar las 251 abiertas y no las cerradas');
        Assert.isNotNull(r.proximaAccion, 'Debe devolver una sola proxima accion');
    }

    @IsTest
    static void usuarioSoloLecturaVeLasAcciones() {
        Account a = asegurado();
        insert TestDataFactory.construirAcciones(2, a.Id, null, 'Renovacion', AccionComercialEstado.OFERTADO, Date.today().addDays(5));
        User lector = crearUsuario('lect', new Set<String>{ PERMSET_CONSULTA });

        ResumenAseguradoController.Resumen r;
        Test.startTest();
        System.runAs(lector) {
            r = ResumenAseguradoController.getResumen(a.Id);
        }
        Test.stopTest();

        Assert.areEqual(2, r.accionesAbiertas, 'Solo lectura puede ver las acciones');
        Assert.isNotNull(r.proximaAccion, 'Solo lectura ve la proxima accion');
    }

    @IsTest
    static void usuarioSinAccesoAlObjetoNoRompeElResumen() {
        Account a = asegurado();
        insert TestDataFactory.construirAcciones(2, a.Id, null, 'Renovacion', AccionComercialEstado.OFERTADO, Date.today().addDays(5));
        User sinAcceso;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            crearPermissionSetSinAcciones();
            sinAcceso = crearUsuario('sinacc', new Set<String>{ 'Test_Sin_Acciones' });
        }

        ResumenAseguradoController.Resumen r;
        Test.startTest();
        System.runAs(sinAcceso) {
            r = ResumenAseguradoController.getResumen(a.Id);
        }
        Test.stopTest();

        Assert.isNotNull(r, 'El resumen debe cargar aunque no haya acceso a acciones');
        Assert.areEqual(0, r.accionesAbiertas, 'Sin acceso al objeto el contador es 0');
        Assert.isNull(r.proximaAccion, 'Sin acceso al objeto no hay proxima accion');
    }

    @IsTest
    static void estadosAbiertosYCerradosNoSeSolapan() {
        for (String estado : AccionComercialEstado.ABIERTAS) {
            Assert.isFalse(AccionComercialEstado.CERRADAS.contains(estado), estado + ' no puede ser abierto y cerrado');
        }
        Assert.areEqual(2, AccionComercialEstado.ABIERTAS.size(), 'Abiertas: Ofertado y No contactado');
        Assert.areEqual(3, AccionComercialEstado.CERRADAS.size(), 'Cerradas: Contactado, Caducado y No aplica');
    }
}
