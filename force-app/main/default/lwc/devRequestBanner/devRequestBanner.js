import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue, notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import NAME from '@salesforce/schema/Dev_Request__c.Name';
import SUMMARY from '@salesforce/schema/Dev_Request__c.Summary__c';
import STATUS from '@salesforce/schema/Dev_Request__c.Status__c';
import TYPE from '@salesforce/schema/Dev_Request__c.Type__c';
import RESOLUTION_TYPE from '@salesforce/schema/Dev_Request__c.Resolution_Type__c';
import ISSUE_NUMBER from '@salesforce/schema/Dev_Request__c.GitHub_Issue_Number__c';
import ISSUE_URL from '@salesforce/schema/Dev_Request__c.GitHub_URL__c';
import { estado, tipoTicket, cargarFuente, RESPUESTA_PROPUESTA, EN_DESARROLLO, RESUELTO } from 'c/ayenticUi';

const FIELDS = [NAME, SUMMARY, STATUS, TYPE, RESOLUTION_TYPE, ISSUE_NUMBER, ISSUE_URL];
const CAMINO_DESARROLLO = ['New', 'In Progress', EN_DESARROLLO, 'Deployed (DEV)', 'Promoted (UAT)', RESUELTO];
const CAMINO_CONSULTA = ['New', 'In Progress', RESPUESTA_PROPUESTA, RESUELTO];
const EN_TRIAGE = ['New', 'In Progress'];
const REFRESH_MS = 15000;

/** Cabecera de la ficha del ticket: tipo, estado, camino y enlace al issue. */
export default class DevRequestBanner extends LightningElement {
    @api recordId;
    record;
    timer;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wired({ data }) {
        if (data) {
            this.record = data;
        }
    }

    // Los workflows de GitHub cambian el estado: refresco periódico de la ficha (también ticketResolution).
    // ponytail: sondeo cada 15 s, como ticketPanel; Platform Event + empApi si hiciera falta tiempo real.
    connectedCallback() {
        cargarFuente(this);
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        this.timer = setInterval(() => notifyRecordUpdateAvailable([{ recordId: this.recordId }]), REFRESH_MS);
    }

    disconnectedCallback() {
        clearInterval(this.timer);
    }

    valor(field) {
        return getFieldValue(this.record, field);
    }

    get name() {
        return this.valor(NAME);
    }

    get summary() {
        return this.valor(SUMMARY);
    }

    get status() {
        return this.valor(STATUS);
    }

    get estado() {
        return estado(this.status);
    }

    get tipo() {
        return tipoTicket(this.valor(TYPE));
    }

    get issueUrl() {
        return this.valor(ISSUE_URL);
    }

    get issueNumber() {
        return this.valor(ISSUE_NUMBER);
    }

    get isConsulta() {
        return (
            this.status === RESPUESTA_PROPUESTA ||
            (this.status === RESUELTO && this.valor(RESOLUTION_TYPE) === 'Sin acción requerida')
        );
    }

    get steps() {
        const camino = this.isConsulta ? CAMINO_CONSULTA : CAMINO_DESARROLLO;
        const actual = camino.indexOf(this.status);
        return camino.map((v, i) => {
            const hecho = i < actual || (i === actual && v === RESUELTO);
            let css = hecho ? 'c-step c-step_done' : 'c-step';
            if (i === actual) {
                css += ' c-step_current';
            }
            return {
                value: v,
                label: estado(v).label,
                css,
                current: i === actual ? 'step' : null,
                sr: hecho ? '(completado)' : ''
            };
        });
    }

    get caminoTexto() {
        if (this.isConsulta) {
            return 'Consulta: la IA propone una respuesta sin cambios de código. Se cierra cuando la aceptas.';
        }
        if (EN_TRIAGE.includes(this.status)) {
            return 'En triage: la IA decide si es una consulta o si requiere desarrollo.';
        }
        return 'Desarrollo: pipeline de agentes hasta una PR, merge humano, pruebas en DEV y validación en UAT.';
    }
}
