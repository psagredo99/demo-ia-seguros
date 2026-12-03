import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import ESTADO from '@salesforce/schema/Poliza__c.Estado__c';
import EFECTO from '@salesforce/schema/Poliza__c.FechaEfecto__c';
import VENCIMIENTO from '@salesforce/schema/Poliza__c.FechaVencimiento__c';
import PRIMA from '@salesforce/schema/Poliza__c.PrimaAnual__c';
import FORMA_PAGO from '@salesforce/schema/Poliza__c.FormaPago__c';

const DIA = 24 * 60 * 60 * 1000;
const AVISO_RENOVACION = 30;
const FORMATO_FECHA = new Intl.DateTimeFormat('es-ES', { day: '2-digit', month: 'short', year: 'numeric' });
const FORMATO_EUROS = new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' });

// 'YYYY-MM-DD' -> fecha local a medianoche (sin desfase de zona horaria)
const aFecha = (texto) => {
    if (!texto) return null;
    const [a, m, d] = texto.split('-').map(Number);
    return new Date(a, m - 1, d);
};

export default class VigenciaPoliza extends LightningElement {
    @api recordId;

    @wire(getRecord, { recordId: '$recordId', fields: [ESTADO, EFECTO, VENCIMIENTO, PRIMA, FORMA_PAGO] })
    poliza;

    get cargada() {
        return !!this.poliza?.data;
    }

    get error() {
        return !!this.poliza?.error;
    }

    get hoy() {
        const h = new Date();
        return new Date(h.getFullYear(), h.getMonth(), h.getDate());
    }

    get efecto() {
        return aFecha(getFieldValue(this.poliza.data, EFECTO));
    }

    get vencimiento() {
        return aFecha(getFieldValue(this.poliza.data, VENCIMIENTO));
    }

    get anulada() {
        return getFieldValue(this.poliza.data, ESTADO) === 'Anulada';
    }

    // Días que faltan hasta el vencimiento (negativo si ya ha vencido)
    get diasRestantes() {
        if (!this.vencimiento) return null;
        return Math.round((this.vencimiento - this.hoy) / DIA);
    }

    get situacion() {
        if (this.anulada) return { texto: 'Anulada', clase: 'slds-badge' };
        const dias = this.diasRestantes;
        if (dias === null) return { texto: 'Sin fechas', clase: 'slds-badge' };
        if (dias < 0) return { texto: 'Vencida', clase: 'slds-badge slds-theme_error' };
        if (dias <= AVISO_RENOVACION) return { texto: 'Renovación próxima', clase: 'slds-badge slds-theme_warning' };
        return { texto: 'En vigor', clase: 'slds-badge slds-theme_success' };
    }

    get textoPlazo() {
        const dias = this.diasRestantes;
        if (this.anulada || dias === null) return '';
        if (dias < 0) return `Venció hace ${-dias} días`;
        if (dias === 0) return 'Vence hoy';
        return `Vence en ${dias} días`;
    }

    get porcentaje() {
        if (!this.efecto || !this.vencimiento) return 0;
        const total = this.vencimiento - this.efecto;
        const transcurrido = this.hoy - this.efecto;
        return Math.min(100, Math.max(0, Math.round((transcurrido / total) * 100)));
    }

    get estiloBarra() {
        return `width:${this.porcentaje}%`;
    }

    get claseBarra() {
        const dias = this.diasRestantes;
        if (dias !== null && dias < 0) return 'slds-progress-bar__value slds-theme_error';
        if (dias !== null && dias <= AVISO_RENOVACION) return 'slds-progress-bar__value slds-theme_warning';
        return 'slds-progress-bar__value';
    }

    get efectoTexto() {
        return this.efecto ? FORMATO_FECHA.format(this.efecto) : '—';
    }

    get vencimientoTexto() {
        return this.vencimiento ? FORMATO_FECHA.format(this.vencimiento) : '—';
    }

    get primaTexto() {
        const prima = getFieldValue(this.poliza.data, PRIMA);
        return prima == null ? '—' : FORMATO_EUROS.format(prima);
    }

    get formaPago() {
        return getFieldValue(this.poliza.data, FORMA_PAGO) || '—';
    }
}
