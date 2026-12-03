import { LightningElement, api, wire } from 'lwc';
import getResumen from '@salesforce/apex/ResumenAseguradoController.getResumen';

const COLUMNAS_POLIZAS = [
    { label: 'Póliza', fieldName: 'Name' },
    { label: 'Ramo', fieldName: 'Ramo__c' },
    { label: 'Vencimiento', fieldName: 'FechaVencimiento__c', type: 'date-local' },
    { label: 'Prima anual (€)', fieldName: 'PrimaAnual__c', type: 'number' }
];
const COLUMNAS_SINIESTROS = [
    { label: 'Siniestro', fieldName: 'Name' },
    { label: 'Tipo', fieldName: 'TipoSiniestro' },
    { label: 'Estado', fieldName: 'Estado__c' },
    { label: 'Prioridad', fieldName: 'Prioridad__c' },
    { label: 'Importe (€)', fieldName: 'ImporteReclamado__c', type: 'number' }
];

export default class ResumenAsegurado extends LightningElement {
    @api recordId;
    columnasPolizas = COLUMNAS_POLIZAS;
    columnasSiniestros = COLUMNAS_SINIESTROS;

    @wire(getResumen, { aseguradoId: '$recordId' })
    resumen;

    /** Hay al menos una acción comercial abierta (el conteo lo calcula Apex). */
    get hayAcciones() {
        return (this.resumen?.data?.accionesAbiertas ?? 0) > 0;
    }

    /** Acción abierta que vence antes, o null. */
    get proximaAccion() {
        return this.resumen?.data?.proximaAccion ?? null;
    }
}
