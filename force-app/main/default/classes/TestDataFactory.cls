/**
 * Datos de prueba comunes.
 */
@IsTest
public class TestDataFactory {
    /** Contador para que ClaveMiembro__c sea única entre llamadas de un mismo test. */
    private static Integer secuenciaAcciones = 0;

    /**
     * Asegurado de prueba.
     * @return cuenta insertada
     */
    public static Account crearAsegurado() {
        Account asegurado = new Account(Name = 'Asegurado Test');
        insert asegurado;
        return asegurado;
    }

    /**
     * Pólizas sin insertar, en vigor, con un año de vigencia que termina dentro de diasHastaVencimiento.
     * @param numero cuántas
     * @param aseguradoId cuenta
     * @param ramo valor de Ramo__c
     * @param diasHastaVencimiento días desde hoy hasta el vencimiento
     * @return pólizas sin insertar
     */
    public static List<Poliza__c> construirPolizas(Integer numero, Id aseguradoId, String ramo, Integer diasHastaVencimiento) {
        List<Poliza__c> polizas = new List<Poliza__c>();
        Date vencimiento = Date.today().addDays(diasHastaVencimiento);
        for (Integer i = 0; i < numero; i++) {
            polizas.add(new Poliza__c(
                Asegurado__c = aseguradoId,
                Ramo__c = ramo,
                Estado__c = PolizaEstado.EN_VIGOR,
                FechaEfecto__c = vencimiento.addYears(-1),
                FechaVencimiento__c = vencimiento,
                PrimaAnual__c = 500
            ));
        }
        return polizas;
    }

    /**
     * Siniestro sin insertar, ocurrido ayer.
     * @param polizaId póliza
     * @param importe importe reclamado
     * @return siniestro sin insertar
     */
    public static Siniestro__c construirSiniestro(Id polizaId, Decimal importe) {
        return new Siniestro__c(
            Poliza__c = polizaId,
            Tipo__c = 'Robo',
            FechaOcurrencia__c = Date.today().addDays(-1),
            ImporteReclamado__c = importe
        );
    }

    /**
     * Acciones comerciales sin insertar, con ClaveMiembro__c única por registro.
     * @param numero cuántas
     * @param aseguradoId cuenta
     * @param polizaId póliza (puede ser null)
     * @param tipologia valor de Tipologia__c
     * @param estado valor de Estado__c (usar AccionComercialEstado)
     * @param finVigencia fecha de fin de vigencia (puede ser null)
     * @return acciones sin insertar
     */
    public static List<Accion_Comercial__c> construirAcciones(Integer numero, Id aseguradoId, Id polizaId, String tipologia, String estado, Date finVigencia) {
        List<Accion_Comercial__c> acciones = new List<Accion_Comercial__c>();
        for (Integer i = 0; i < numero; i++) {
            secuenciaAcciones++;
            acciones.add(new Accion_Comercial__c(
                Asegurado__c = aseguradoId,
                Poliza__c = polizaId,
                Tipologia__c = tipologia,
                Estado__c = estado,
                FinVigencia__c = finVigencia,
                ClaveMiembro__c = tipologia + '-TEST-' + secuenciaAcciones
            ));
        }
        return acciones;
    }

    /**
     * Perfil base para usuarios de prueba: 'Standard User' (da lectura de Account, que los permission sets
     * de seguros no incluyen). Si no existe, el primer perfil estándar de licencia Salesforce sin Modify All
     * Data, ordenado por nombre para que sea determinista.
     * @return perfil
     */
    public static Profile perfilBaseUsuarioPrueba() {
        List<Profile> estandar = [SELECT Id, Name FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        if (!estandar.isEmpty()) {
            return estandar[0];
        }
        return [
            SELECT Id, Name FROM Profile
            WHERE UserLicense.Name = 'Salesforce' AND UserType = 'Standard'
                AND PermissionsModifyAllData = false AND PermissionsViewAllData = false
            ORDER BY Name ASC LIMIT 1
        ];
    }

    /**
     * Usuario de prueba con el perfil base y los permission sets indicados.
     * @param alias alias (también base del username y el email)
     * @param permissionSets nombres de los permission sets a asignar
     * @return usuario insertado
     */
    public static User crearUsuarioConPermisos(String alias, Set<String> permissionSets) {
        User usuario = new User(
            Alias = alias, Username = alias + System.currentTimeMillis() + '@test.seguros.demo',
            Email = alias + '@test.seguros.demo', LastName = alias, ProfileId = perfilBaseUsuarioPrueba().Id,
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

    /**
     * Copia de lectura de un permission set sin los permisos de un objeto.
     * @param origenName permission set de origen
     * @param nuevoName nombre del permission set que se crea
     * @param objetoExcluido API name del objeto que se quita
     * @return permission set insertado
     */
    public static PermissionSet crearPermissionSetSinObjeto(String origenName, String nuevoName, String objetoExcluido) {
        PermissionSet origen = [SELECT Id FROM PermissionSet WHERE Name = :origenName LIMIT 1];
        PermissionSet nuevo = new PermissionSet(Name = nuevoName, Label = nuevoName);
        insert nuevo;
        List<ObjectPermissions> objetos = new List<ObjectPermissions>();
        for (ObjectPermissions op : [
            SELECT SobjectType, PermissionsRead FROM ObjectPermissions
            WHERE ParentId = :origen.Id AND SobjectType != :objetoExcluido
        ]) {
            objetos.add(new ObjectPermissions(ParentId = nuevo.Id, SobjectType = op.SobjectType, PermissionsRead = op.PermissionsRead));
        }
        insert objetos;
        List<FieldPermissions> campos = new List<FieldPermissions>();
        for (FieldPermissions fp : [
            SELECT SobjectType, Field, PermissionsRead FROM FieldPermissions
            WHERE ParentId = :origen.Id AND SobjectType != :objetoExcluido
        ]) {
            campos.add(new FieldPermissions(ParentId = nuevo.Id, SobjectType = fp.SobjectType, Field = fp.Field, PermissionsRead = fp.PermissionsRead, PermissionsEdit = false));
        }
        insert campos;
        return nuevo;
    }
}
