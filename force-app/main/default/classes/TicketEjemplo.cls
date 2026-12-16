/**
 * Ticket de ejemplo con datos reales de la org, para rellenar el formulario de la pestaña Tickets en las demos
 * (botón Autorrellenar). Cada llamada elige al azar un caso y un registro, así dos demos seguidas no repiten.
 * No crea nada: solo devuelve el formulario relleno.
 * ponytail: casos fijos en código; pasarlos a Custom Metadata si preventa quiere editarlos sin desplegar.
 */
public with sharing class TicketEjemplo {
    /**
     * @param tipo 'Incidencia' o 'Mejora'
     * @return formulario relleno o null si la org no tiene datos para ningún caso
     */
    public static TicketController.TicketInput crear(String tipo) {
        List<Siniestro__c> siniestros = new SiniestroSelector().selectAbiertosPorImporte();
        List<Poliza__c> polizas = new PolizaSelector().selectVigentesQueVencenAntesDe(Date.today().addDays(90));
        List<TicketController.TicketInput> casos = tipo == 'Mejora' ? mejoras(siniestros, polizas) : incidencias(siniestros, polizas);
        return casos.isEmpty() ? null : casos[azar(casos.size())];
    }

    private static List<TicketController.TicketInput> incidencias(List<Siniestro__c> sins, List<Poliza__c> pols) {
        List<TicketController.TicketInput> r = new List<TicketController.TicketInput>();
        if (!sins.isEmpty()) {
            Siniestro__c s = sins[azar(sins.size())];
            r.add(ticket('Incidencia',
                'El siniestro ' + s.Name + ' sale con prioridad ' + s.Prioridad__c + ' y no cuadra con su importe',
                'El siniestro ' + s.Name + ' (' + s.Tipo__c + ', póliza ' + s.Poliza__r.Name + ' de ' + s.Poliza__r.Asegurado__r.Name +
                    ') tiene un importe reclamado de ' + euros(s.ImporteReclamado__c) + ' y aparece con prioridad ' + s.Prioridad__c +
                    '. Con ese importe esperaba otra prioridad y no sé si es un error o una regla que desconozco.',
                new List<String>{ 'Abrir el siniestro ' + s.Name, 'Mirar el campo Prioridad', 'Compararlo con el importe reclamado' },
                'Que la prioridad corresponda al importe según las reglas vigentes, o saber por qué no.', null,
                new List<TicketController.AffectedRecord>{ afectado('Siniestro__c', 'Siniestro', s.Id, s.Name) }));
            Siniestro__c c = sins[azar(sins.size())];
            r.add(ticket('Incidencia',
                'Carlos Ruiz no puede modificar el siniestro ' + c.Name,
                'Carlos Ruiz abre el siniestro ' + c.Name + ' de ' + c.Poliza__r.Asegurado__r.Name +
                    ' para actualizar el importe y no le aparece el botón Modificar. A otros compañeros sí les sale.',
                new List<String>{ 'Entrar como Carlos Ruiz', 'Abrir el siniestro ' + c.Name, 'Buscar el botón Modificar' },
                'Que Carlos pueda editar el siniestro, o saber por qué no puede.', null,
                new List<TicketController.AffectedRecord>{ afectado('Siniestro__c', 'Siniestro', c.Id, c.Name) }));
        }
        if (!pols.isEmpty()) {
            Poliza__c p = pols[azar(pols.size())];
            r.add(ticket('Incidencia',
                'La póliza ' + p.Name + ' no aparece en la lista «Vencen en 90 días»',
                'La póliza ' + p.Name + ' (' + p.Ramo__c + ') de ' + p.Asegurado__r.Name + ' vence el ' + fecha(p.FechaVencimiento__c) +
                    ' y no la veo en la vista de pólizas que vencen en 90 días, así que se nos puede pasar la renovación.',
                new List<String>{ 'Ir a la pestaña Pólizas', 'Abrir la vista «Vencen en 90 días»', 'Buscar la póliza ' + p.Name },
                'Ver en esa lista todas las pólizas en vigor que vencen en los próximos 90 días.', null,
                new List<TicketController.AffectedRecord>{ afectado('Poliza__c', 'Póliza', p.Id, p.Name) }));
        }
        return r;
    }

    private static List<TicketController.TicketInput> mejoras(List<Siniestro__c> sins, List<Poliza__c> pols) {
        List<TicketController.TicketInput> r = new List<TicketController.TicketInput>();
        if (!pols.isEmpty()) {
            Poliza__c p = pols[azar(pols.size())];
            r.add(ticket('Mejora',
                'Ver la prima anual total del asegurado en su ficha 360',
                'Cuando preparo una renovación, como la de la póliza ' + p.Name + ' de ' + p.Asegurado__r.Name +
                    ', tengo que sumar a mano las primas de todas sus pólizas para saber cuánto factura el cliente.',
                null, null,
                '- La ficha 360 del asegurado muestra la suma de la prima anual de sus pólizas en vigor.\n' +
                    '- Las pólizas anuladas o vencidas no suman.\n- Se ve igual para tramitadores y para consulta.',
                new List<TicketController.AffectedRecord>{ afectado('Account', 'Asegurado', p.Asegurado__c, p.Asegurado__r.Name) }));
            Poliza__c q = pols[azar(pols.size())];
            r.add(ticket('Mejora',
                'Avisar al gestor cuando una póliza con siniestros abiertos entra en renovación',
                'La póliza ' + q.Name + ' (' + q.Ramo__c + ') vence el ' + fecha(q.FechaVencimiento__c) +
                    '. Si tiene siniestros abiertos hay que revisarla antes de ofrecer la renovación, y hoy nadie nos avisa.',
                null, null,
                '- Cuando una póliza en vigor entra en su ventana de renovación y tiene siniestros abiertos, el gestor recibe un aviso.\n' +
                    '- El aviso enlaza la póliza y sus siniestros abiertos.\n- La antelación depende del ramo y se configura sin tocar código.',
                new List<TicketController.AffectedRecord>{ afectado('Poliza__c', 'Póliza', q.Id, q.Name) }));
        }
        if (!sins.isEmpty()) {
            Siniestro__c s = sins[azar(sins.size())];
            r.add(ticket('Mejora',
                'Mostrar el importe reservado junto al reclamado en los siniestros del asegurado',
                'En la ficha de ' + s.Poliza__r.Asegurado__r.Name + ' veo el importe reclamado del siniestro ' + s.Name +
                    ' pero no lo que tenemos reservado, y tengo que abrir cada siniestro para compararlo.',
                null, null,
                '- La tabla de siniestros de la ficha 360 muestra el importe reservado al lado del reclamado.\n' +
                    '- Si no hay reserva, la celda queda vacía.\n- Formato en euros, igual que el importe reclamado.',
                new List<TicketController.AffectedRecord>{ afectado('Siniestro__c', 'Siniestro', s.Id, s.Name) }));
        }
        return r;
    }

    private static TicketController.TicketInput ticket(String tipo, String titulo, String descripcion, List<String> pasos,
            String esperado, String criterios, List<TicketController.AffectedRecord> afectados) {
        TicketController.TicketInput t = new TicketController.TicketInput();
        t.ticketType = tipo;
        t.title = titulo;
        t.description = descripcion;
        t.stepsToReproduce = pasos == null ? null : String.join(pasos, '\n');
        t.expectedResult = esperado;
        t.acceptanceCriteria = criterios;
        t.affectedRecords = afectados;
        return t;
    }

    private static TicketController.AffectedRecord afectado(String api, String etiqueta, Id recordId, String nombre) {
        TicketController.AffectedRecord a = new TicketController.AffectedRecord();
        a.objectApiName = api;
        a.objectLabel = etiqueta;
        a.recordId = recordId;
        a.label = nombre;
        return a;
    }

    private static String euros(Decimal importe) {
        return importe == null ? '—' : importe.setScale(0).format() + ' €';
    }

    // Siempre dd/MM/aaaa: el texto va al issue y lo leen la IA y el equipo, sea cual sea el idioma de quien lo crea
    private static String fecha(Date d) {
        return Datetime.newInstance(d, Time.newInstance(0, 0, 0, 0)).format('dd/MM/yyyy');
    }

    private static Integer azar(Integer n) {
        return Math.mod(Math.abs(Crypto.getRandomInteger()), n);
    }
}
