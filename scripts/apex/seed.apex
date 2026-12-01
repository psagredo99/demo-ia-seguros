// Datos ficticios de la demo: 25 asegurados, 6 mediadores, 80 pólizas, 40 siniestros y 21 acciones comerciales. Siempre los mismos.
List<String> nombres = new List<String>{
    'María García López', 'José Martínez Ruiz', 'Lucía Fernández Gil', 'Javier Sánchez Mora', 'Carmen Romero Díaz',
    'Antonio Navarro Vega', 'Laura Torres Molina', 'Manuel Ortega Ramos', 'Elena Castro Blanco', 'Pablo Rubio Serrano',
    'Isabel Delgado Marín', 'Sergio Morales Cano', 'Ana Iglesias Prieto', 'David Herrera Lozano', 'Marta Garrido Peña',
    'Raúl Domínguez Soto', 'Cristina Vázquez León', 'Alberto Gil Fuentes', 'Patricia Moreno Cruz', 'Fernando Ramos Calvo',
    'Silvia Pascual Ibáñez', 'Diego Santos Herrero', 'Beatriz Lorenzo Nieto', 'Rubén Cabrera Arias', 'Nuria Medina Rojas'
};
List<Account> asegurados = new List<Account>();
for (String nombre : nombres) {
    asegurados.add(new Account(Name = nombre));
}
insert asegurados;

List<Mediador__c> mediadores = new List<Mediador__c>{
    new Mediador__c(Name = 'Agencia Centro Madrid', Codigo__c = 'MED-001', Canal__c = 'Agente_exclusivo', Email__c = 'centro@mediadores.example'),
    new Mediador__c(Name = 'Correduría Levante', Codigo__c = 'MED-002', Canal__c = 'Corredor', Email__c = 'levante@mediadores.example'),
    new Mediador__c(Name = 'Oficina Sevilla Nervión', Codigo__c = 'MED-003', Canal__c = 'Oficina', Email__c = 'nervion@mediadores.example'),
    new Mediador__c(Name = 'Canal Digital', Codigo__c = 'MED-004', Canal__c = 'Digital', Email__c = 'digital@mediadores.example'),
    new Mediador__c(Name = 'Agencia Norte Bilbao', Codigo__c = 'MED-005', Canal__c = 'Agente_exclusivo', Email__c = 'bilbao@mediadores.example'),
    new Mediador__c(Name = 'Correduría Atlántica', Codigo__c = 'MED-006', Canal__c = 'Corredor', Email__c = 'atlantica@mediadores.example', Activo__c = false)
};
insert mediadores;

List<String> ramos = new List<String>{ 'Auto', 'Hogar', 'Salud', 'Vida', 'Decesos' };
Map<String, Decimal> capital = new Map<String, Decimal>{ 'Auto' => 30000, 'Hogar' => 150000, 'Salud' => 50000, 'Vida' => 100000, 'Decesos' => 6000 };
List<String> pagos = new List<String>{ 'Anual', 'Semestral', 'Trimestral', 'Mensual' };
List<Poliza__c> polizas = new List<Poliza__c>();
for (Integer i = 0; i < 80; i++) {
    Integer dias = Math.mod(i * 37, 160) - 30; // vencimiento entre hace 30 días y dentro de 129
    Integer r = Math.mod(i, 10);
    String estado = dias < 0 ? 'Vencida' : r == 7 ? 'Suspendida' : r == 9 ? 'Anulada' : 'En_vigor';
    String ramo = ramos[Math.mod(i, 5)];
    Date vencimiento = Date.today().addDays(dias);
    polizas.add(new Poliza__c(
        Asegurado__c = asegurados[Math.mod(i, 25)].Id,
        Mediador__c = mediadores[Math.mod(i, 6)].Id,
        Ramo__c = ramo,
        Estado__c = estado,
        FechaEfecto__c = vencimiento.addYears(-1),
        FechaVencimiento__c = vencimiento,
        PrimaAnual__c = 200 + Math.mod(i * 53, 1800),
        CapitalAsegurado__c = capital.get(ramo),
        FormaPago__c = pagos[Math.mod(i, 4)]
    ));
}
insert polizas;

Map<String, List<String>> tipos = new Map<String, List<String>>{
    'Auto' => new List<String>{ 'Colision', 'Robo', 'Responsabilidad_civil' },
    'Hogar' => new List<String>{ 'Danos_por_agua', 'Incendio', 'Robo' },
    'Salud' => new List<String>{ 'Asistencia_sanitaria' },
    'Vida' => new List<String>{ 'Fallecimiento' },
    'Decesos' => new List<String>{ 'Fallecimiento' }
};
List<String> estados = new List<String>{ 'Abierto', 'En_peritacion', 'Aceptado', 'Rechazado', 'Pagado', 'Cerrado' };
List<Siniestro__c> siniestros = new List<Siniestro__c>();
for (Integer j = 0; j < 40; j++) {
    Poliza__c poliza = polizas[Math.mod(j * 2, 80)];
    Integer transcurridos = Math.min(poliza.FechaEfecto__c.daysBetween(Date.today()), 364);
    Date ocurrencia = poliza.FechaEfecto__c.addDays(Math.mod(j * 29, transcurridos));
    Date declaracion = ocurrencia.addDays(Math.mod(j, 5));
    if (declaracion > Date.today()) {
        declaracion = Date.today();
    }
    List<String> posibles = tipos.get(poliza.Ramo__c);
    String estado = estados[Math.mod(j, 6)];
    Decimal importe = 300 + Math.mod(j * 977, 18000);
    siniestros.add(new Siniestro__c(
        Poliza__c = poliza.Id,
        Tipo__c = posibles[Math.mod(j, posibles.size())],
        Estado__c = estado,
        FechaOcurrencia__c = ocurrencia,
        FechaDeclaracion__c = declaracion,
        ImporteReclamado__c = importe,
        ImporteReservado__c = (estado == 'Aceptado' || estado == 'Pagado') ? (importe * 0.8).setScale(2) : null,
        Descripcion__c = 'Siniestro de prueba ' + (j + 1) + ' declarado por el asegurado.'
    ));
}
insert siniestros;
System.debug('Asegurados: ' + asegurados.size() + ' · Pólizas: ' + polizas.size() + ' · Siniestros: ' + siniestros.size());

// Acciones comerciales de ejemplo. En producción llegarían de la activación de campañas.
List<Poliza__c> carteraAC = [SELECT Id, Name, Asegurado__c, Ramo__c, Estado__c, FechaVencimiento__c FROM Poliza__c ORDER BY Name];
List<String> tipologias = new List<String>{ 'Retencion', 'Fidelizacion', 'VentaCruzada' };
List<String> estadosAC = new List<String>{ 'Ofertado', 'Ofertado', 'Contactado', 'No_contactado', 'Caducado' };
List<String> resultados = new List<String>{ 'Interesado', 'Rechazada', 'Contratada' };
List<Accion_Comercial__c> acciones = new List<Accion_Comercial__c>();
for (Integer k = 0; k < carteraAC.size(); k += 4) {
    Poliza__c p = carteraAC[k];
    String tipologia = tipologias[Math.mod(k / 4, 3)];
    String estado = estadosAC[Math.mod(k / 4, 5)];
    acciones.add(new Accion_Comercial__c(
        Asegurado__c = p.Asegurado__c,
        Poliza__c = p.Id,
        Tipologia__c = tipologia,
        ClaveMiembro__c = tipologia.toUpperCase() + '-' + p.Name,
        Estado__c = estado,
        Resultado__c = estado == 'Contactado' ? resultados[Math.mod(k / 4, 3)] : null,
        Prioridad__c = 'Media',
        FinVigencia__c = estado == 'Caducado' ? Date.today().addDays(-5) : Date.today().addDays(15 + Math.mod(k, 30))
    ));
}
// Una renovación ya trabajada por el gestor dentro de la ventana: POL-12 no debe duplicarla ni pisarla.
for (Poliza__c p : carteraAC) {
    Integer faltan = Date.today().daysBetween(p.FechaVencimiento__c);
    if (p.Estado__c == 'En_vigor' && p.Ramo__c == 'Hogar' && faltan > 0 && faltan <= 45) {
        acciones.add(new Accion_Comercial__c(
            Asegurado__c = p.Asegurado__c,
            Poliza__c = p.Id,
            Tipologia__c = 'Renovacion',
            ClaveMiembro__c = 'RENOVACION-' + p.Name,
            Estado__c = 'Contactado',
            Resultado__c = 'Interesado',
            Prioridad__c = 'Media',
            FinVigencia__c = p.FechaVencimiento__c
        ));
        break;
    }
}
insert acciones;
System.debug('Acciones comerciales: ' + acciones.size());
