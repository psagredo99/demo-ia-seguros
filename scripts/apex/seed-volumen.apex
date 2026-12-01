// Volumen adicional para que el entorno parezca real. Datos ficticios y siempre los mismos.
// Se ejecuta después de seed.apex y de crear los usuarios: reparte la cartera nueva entre el administrador y Laura Martín.
List<User> laura = [SELECT Id FROM User WHERE FirstName = 'Laura' AND LastName = 'Martín' AND IsActive = true LIMIT 1];
Id gestorA = UserInfo.getUserId();
Id gestorB = laura.isEmpty() ? gestorA : laura[0].Id;

// Direcciones
List<String> calles = new List<String>{ 'Calle Mayor', 'Avenida de la Constitución', 'Calle Real', 'Calle del Sol', 'Avenida de Andalucía',
    'Calle Nueva', 'Plaza de España', 'Calle San Juan', 'Avenida del Puerto', 'Calle de la Paz' };
List<List<String>> ciudades = new List<List<String>>{
    new List<String>{ 'Madrid', 'Madrid', '28' }, new List<String>{ 'Barcelona', 'Barcelona', '08' },
    new List<String>{ 'Valencia', 'Valencia', '46' }, new List<String>{ 'Sevilla', 'Sevilla', '41' },
    new List<String>{ 'Zaragoza', 'Zaragoza', '50' }, new List<String>{ 'Málaga', 'Málaga', '29' },
    new List<String>{ 'Bilbao', 'Bizkaia', '48' }, new List<String>{ 'Valladolid', 'Valladolid', '47' },
    new List<String>{ 'Alicante', 'Alicante', '03' }, new List<String>{ 'Murcia', 'Murcia', '30' },
    new List<String>{ 'A Coruña', 'A Coruña', '15' }, new List<String>{ 'Granada', 'Granada', '18' },
    new List<String>{ 'Palma', 'Illes Balears', '07' }, new List<String>{ 'Santander', 'Cantabria', '39' },
    new List<String>{ 'Oviedo', 'Asturias', '33' }
};

// 125 asegurados nuevos (150 en total)
List<String> pila = new List<String>{ 'María', 'José', 'Lucía', 'Javier', 'Carmen', 'Antonio', 'Sofía', 'Manuel', 'Elena', 'Pablo',
    'Isabel', 'Sergio', 'Ana', 'David', 'Marta', 'Raúl', 'Cristina', 'Alberto', 'Patricia', 'Fernando',
    'Daniel', 'Paula', 'Hugo', 'Irene', 'Álvaro', 'Claudia', 'Jorge', 'Andrea', 'Miguel', 'Teresa' };
List<String> apellidos = new List<String>{ 'García', 'Fernández', 'González', 'Rodríguez', 'López', 'Martínez', 'Sánchez', 'Pérez',
    'Gómez', 'Martín', 'Jiménez', 'Hernández', 'Ruiz', 'Díaz', 'Moreno', 'Muñoz', 'Álvarez', 'Romero', 'Gutiérrez', 'Alonso',
    'Navarro', 'Torres', 'Domínguez', 'Vázquez', 'Ramos', 'Gil', 'Ramírez', 'Serrano', 'Blanco', 'Molina' };
List<Account> nuevosAsegurados = new List<Account>();
for (Integer a = 0; a < 125; a++) {
    Integer s1 = Math.mod(a * 7 + 3, 30);
    Integer s2 = Math.mod(a * 11 + 5, 30);
    if (s1 == s2) {
        s2 = Math.mod(s2 + 1, 30);
    }
    nuevosAsegurados.add(new Account(
        Name = pila[Math.mod(a, 30)] + ' ' + apellidos[s1] + ' ' + apellidos[s2],
        OwnerId = Math.mod(a, 2) == 0 ? gestorB : gestorA
    ));
}
insert nuevosAsegurados;

// Dirección para todos los asegurados que no la tengan (también los de seed.apex)
List<Account> sinDireccion = [SELECT Id FROM Account WHERE BillingCity = null ORDER BY CreatedDate, Name];
for (Integer i = 0; i < sinDireccion.size(); i++) {
    List<String> c = ciudades[Math.mod(i * 7, ciudades.size())];
    sinDireccion[i].BillingStreet = calles[Math.mod(i * 3, calles.size())] + ', ' + (1 + Math.mod(i * 13, 120));
    sinDireccion[i].BillingCity = c[0];
    sinDireccion[i].BillingState = c[1];
    sinDireccion[i].BillingPostalCode = c[2] + ('00' + String.valueOf(1 + Math.mod(i * 7, 50))).right(3);
    sinDireccion[i].BillingCountry = 'España';
}
update sinDireccion;

// 6 mediadores nuevos (12 en total)
insert new List<Mediador__c>{
    new Mediador__c(Name = 'Agencia Valencia Ruzafa', Codigo__c = 'MED-007', Canal__c = 'Agente_exclusivo', Email__c = 'ruzafa@mediadores.example'),
    new Mediador__c(Name = 'Correduría Mediterránea', Codigo__c = 'MED-008', Canal__c = 'Corredor', Email__c = 'mediterranea@mediadores.example'),
    new Mediador__c(Name = 'Oficina Zaragoza Centro', Codigo__c = 'MED-009', Canal__c = 'Oficina', Email__c = 'zaragoza@mediadores.example'),
    new Mediador__c(Name = 'Agencia Málaga Costa', Codigo__c = 'MED-010', Canal__c = 'Agente_exclusivo', Email__c = 'malaga@mediadores.example'),
    new Mediador__c(Name = 'Correduría Cantábrica', Codigo__c = 'MED-011', Canal__c = 'Corredor', Email__c = 'cantabrica@mediadores.example'),
    new Mediador__c(Name = 'Oficina A Coruña', Codigo__c = 'MED-012', Canal__c = 'Oficina', Email__c = 'coruna@mediadores.example')
};
List<Mediador__c> red = [SELECT Id FROM Mediador__c WHERE Activo__c = true ORDER BY Codigo__c];

// Pólizas: de 1 a 4 por asegurado nuevo, vencimientos entre hace 60 días y dentro de 299
List<String> ramos = new List<String>{ 'Auto', 'Hogar', 'Salud', 'Vida', 'Decesos' };
Map<String, Decimal> primaBase = new Map<String, Decimal>{ 'Auto' => 320, 'Hogar' => 160, 'Salud' => 620, 'Vida' => 210, 'Decesos' => 90 };
Map<String, Decimal> capitalBase = new Map<String, Decimal>{ 'Auto' => 25000, 'Hogar' => 120000, 'Salud' => 50000, 'Vida' => 90000, 'Decesos' => 5000 };
List<String> pagos = new List<String>{ 'Anual', 'Semestral', 'Trimestral', 'Mensual' };
List<Poliza__c> nuevasPolizas = new List<Poliza__c>();
Integer n = 0;
for (Integer a = 0; a < nuevosAsegurados.size(); a++) {
    Integer cuantas = 1 + Math.mod(a, 4);
    for (Integer p = 0; p < cuantas; p++) {
        Integer dias = Math.mod(n * 37, 360) - 60;
        Integer r = Math.mod(n, 10);
        String ramo = ramos[Math.mod(a + p, 5)];
        Date vencimiento = Date.today().addDays(dias);
        nuevasPolizas.add(new Poliza__c(
            Asegurado__c = nuevosAsegurados[a].Id,
            OwnerId = nuevosAsegurados[a].OwnerId,
            Mediador__c = red[Math.mod(n, red.size())].Id,
            Ramo__c = ramo,
            Estado__c = dias < 0 ? 'Vencida' : r == 7 ? 'Suspendida' : r == 9 ? 'Anulada' : 'En_vigor',
            FechaEfecto__c = vencimiento.addYears(-1),
            FechaVencimiento__c = vencimiento,
            PrimaAnual__c = primaBase.get(ramo) + Math.mod(n * 53, 900),
            CapitalAsegurado__c = capitalBase.get(ramo) + 5000 * Math.mod(n, 7),
            FormaPago__c = pagos[Math.mod(n, 4)]
        ));
        n++;
    }
}
insert nuevasPolizas;
nuevasPolizas = [SELECT Id, Name, Asegurado__c, OwnerId, Ramo__c, FechaEfecto__c FROM Poliza__c WHERE Id IN :nuevasPolizas ORDER BY Name];

// 120 siniestros nuevos, dentro de la vigencia de su póliza
Map<String, List<String>> tipos = new Map<String, List<String>>{
    'Auto' => new List<String>{ 'Colision', 'Robo', 'Responsabilidad_civil' },
    'Hogar' => new List<String>{ 'Danos_por_agua', 'Incendio', 'Robo' },
    'Salud' => new List<String>{ 'Asistencia_sanitaria' },
    'Vida' => new List<String>{ 'Fallecimiento' },
    'Decesos' => new List<String>{ 'Fallecimiento' }
};
Map<String, String> descripciones = new Map<String, String>{
    'Colision' => 'Colisión por alcance en vía urbana. Daños en paragolpes y portón trasero; el contrario reconoce la culpa.',
    'Robo' => 'Robo con fuerza. El asegurado aporta denuncia policial y relación de bienes sustraídos.',
    'Responsabilidad_civil' => 'Daños a un tercero. Pendiente de recibir la reclamación formal y el parte amistoso.',
    'Danos_por_agua' => 'Fuga en tubería del baño con filtración al piso inferior. Se solicita fontanero y perito.',
    'Incendio' => 'Incendio en cocina por cortocircuito de electrodoméstico. Daños en mobiliario y revestimientos.',
    'Asistencia_sanitaria' => 'Intervención quirúrgica programada en centro concertado. Se adjunta informe médico.',
    'Fallecimiento' => 'Comunicación de fallecimiento por parte de los beneficiarios. Documentación en revisión.'
};
List<String> estados = new List<String>{ 'Abierto', 'En_peritacion', 'Aceptado', 'Rechazado', 'Pagado', 'Cerrado' };
List<Siniestro__c> nuevosSiniestros = new List<Siniestro__c>();
for (Integer j = 0; j < 120; j++) {
    Poliza__c poliza = nuevasPolizas[Math.mod(j * 3, nuevasPolizas.size())];
    Integer transcurridos = Math.min(poliza.FechaEfecto__c.daysBetween(Date.today()), 364);
    Date ocurrencia = poliza.FechaEfecto__c.addDays(Math.mod(j * 29 + 11, transcurridos));
    Date declaracion = ocurrencia.addDays(Math.mod(j, 5));
    if (declaracion > Date.today()) {
        declaracion = Date.today();
    }
    List<String> posibles = tipos.get(poliza.Ramo__c);
    String tipo = posibles[Math.mod(j, posibles.size())];
    String estado = estados[Math.mod(j, 6)];
    Decimal importe = 250 + Math.mod(j * 977 + 131, 24000);
    nuevosSiniestros.add(new Siniestro__c(
        Poliza__c = poliza.Id,
        OwnerId = poliza.OwnerId,
        Tipo__c = tipo,
        Estado__c = estado,
        FechaOcurrencia__c = ocurrencia,
        FechaDeclaracion__c = declaracion,
        ImporteReclamado__c = importe,
        ImporteReservado__c = (estado == 'Aceptado' || estado == 'Pagado') ? (importe * 0.8).setScale(2) : null,
        Descripcion__c = descripciones.get(tipo)
    ));
}
insert nuevosSiniestros;

// Acciones comerciales sobre una de cada tres pólizas nuevas (sin renovaciones: eso lo hace POL-12)
List<String> tipologias = new List<String>{ 'Retencion', 'Fidelizacion', 'VentaCruzada' };
Map<String, String> prioridad = new Map<String, String>{ 'Retencion' => 'Alta', 'Fidelizacion' => 'Baja', 'VentaCruzada' => 'Media' };
Map<String, String> motivo = new Map<String, String>{
    'Retencion' => 'Riesgo de baja detectado en la última interacción',
    'Fidelizacion' => 'Cliente con más de una póliza y sin siniestros recientes',
    'VentaCruzada' => 'Cliente sin otros ramos contratados'
};
List<String> estadosAC = new List<String>{ 'Ofertado', 'Ofertado', 'Contactado', 'No_contactado', 'Caducado', 'No_aplica' };
List<String> resultados = new List<String>{ 'Interesado', 'Rechazada', 'Contratada' };
List<Accion_Comercial__c> nuevasAcciones = new List<Accion_Comercial__c>();
for (Integer k = 0; k < nuevasPolizas.size(); k += 3) {
    Poliza__c p = nuevasPolizas[k];
    Integer m = k / 3;
    String tipologia = tipologias[Math.mod(m, 3)];
    String estado = estadosAC[Math.mod(m, 6)];
    nuevasAcciones.add(new Accion_Comercial__c(
        Asegurado__c = p.Asegurado__c,
        Poliza__c = p.Id,
        OwnerId = p.OwnerId,
        Tipologia__c = tipologia,
        ClaveMiembro__c = tipologia.toUpperCase() + '-' + p.Name,
        Estado__c = estado,
        Resultado__c = estado == 'Contactado' ? resultados[Math.mod(m, 3)] : null,
        Prioridad__c = prioridad.get(tipologia),
        Motivo__c = motivo.get(tipologia),
        FinVigencia__c = estado == 'Caducado' ? Date.today().addDays(-1 - Math.mod(m, 20)) : Date.today().addDays(5 + Math.mod(m * 7, 56))
    ));
}
insert nuevasAcciones;

System.debug('Nuevos · asegurados: ' + nuevosAsegurados.size() + ' · pólizas: ' + nuevasPolizas.size()
    + ' · siniestros: ' + nuevosSiniestros.size() + ' · acciones: ' + nuevasAcciones.size());
