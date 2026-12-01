import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getConfig from '@salesforce/apex/AyenticAdminController.getConfig';
import saveConfig from '@salesforce/apex/AyenticAdminController.saveConfig';
import getIntegrations from '@salesforce/apex/AyenticAdminController.getIntegrations';
import saveIntegration from '@salesforce/apex/AyenticAdminController.saveIntegration';
import testGitHubConnection from '@salesforce/apex/AyenticAdminController.testGitHubConnection';
import getTicketCounts from '@salesforce/apex/AyenticAdminController.getTicketCounts';
import { ESTADOS, RESPUESTA_PROPUESTA, RESUELTO, mensajeError } from 'c/ayenticUi';

const MODELOS = [
    { value: 'claude-opus-5-5', label: 'Claude Opus 5.5', desc: 'Máxima calidad en diseño y código. Recomendado.' },
    { value: 'claude-sonnet-5-5', label: 'Claude Sonnet 5.5', desc: 'Más rápido y económico para cambios acotados.' }
];

const UMBRAL_TEXTO = {
    1: 'Todos los bugs y mejoras van a modo asistido.',
    2: 'Solo los cambios triviales (score 1) van al pipeline autónomo.',
    3: 'Score 1-2 al pipeline autónomo; desde 3, modo asistido.',
    4: 'Recomendado: score 1-3 al pipeline autónomo; 4-5, modo asistido.',
    5: 'Solo la complejidad máxima (score 5) va a modo asistido.'
};

// GitHub es la integración activa (repo en GitHub_Config__mdt). El resto se muestran como disponibles:
// solo datos no secretos; las credenciales van en una Named Credential.
const INTEGRACIONES = [
    {
        name: 'GitHub',
        icon: 'standard:code_playground',
        desc: 'Issues, pipeline de agentes y pull requests. Integración activa del pipeline.'
    },
    {
        name: 'Jira',
        icon: 'standard:task',
        desc: 'Crear y sincronizar incidencias con el proyecto de Jira del cliente.',
        secret: 'Email y API Token',
        fields: [
            { key: 'baseUrl', label: 'URL de Jira', placeholder: 'https://empresa.atlassian.net', type: 'url' },
            { key: 'projectKey', label: 'Clave del proyecto', placeholder: 'SEG' },
            { key: 'issueType', label: 'Tipo de issue', placeholder: 'Bug' }
        ]
    },
    {
        name: 'ServiceNow',
        icon: 'standard:incident',
        desc: 'Abrir incidencias ITSM y seguir su estado.',
        secret: 'Usuario y contraseña',
        fields: [
            {
                key: 'instanceUrl',
                label: 'URL de la instancia',
                placeholder: 'https://empresa.service-now.com',
                type: 'url'
            },
            { key: 'assignmentGroup', label: 'Grupo de asignación', placeholder: 'Soporte Salesforce' },
            { key: 'category', label: 'Categoría', placeholder: 'Software' }
        ]
    },
    {
        name: 'Slack',
        icon: 'standard:live_chat',
        desc: 'Avisos al equipo cuando cambia el estado de un ticket.',
        secret: 'Bot Token',
        fields: [{ key: 'channel', label: 'Canal', placeholder: '#soporte-salesforce' }]
    },
    {
        name: 'Azure DevOps',
        icon: 'standard:work_order',
        desc: 'Work items y sprints en Azure Boards.',
        secret: 'Personal Access Token (PAT)',
        fields: [
            { key: 'organization', label: 'Organización', placeholder: 'empresa' },
            { key: 'project', label: 'Proyecto', placeholder: 'Seguros' },
            { key: 'workItemType', label: 'Tipo de work item', placeholder: 'Bug' }
        ]
    }
];

export default class AyenticAdminPanel extends LightningElement {
    config;
    draft = {};
    integrations = {};
    counts = {};
    wiredConfig;
    wiredIntegrations;
    wiredCounts;
    editing = null;
    form = {};
    saving = false;
    testing = false;

    @wire(getConfig)
    wiredCfg(result) {
        this.wiredConfig = result;
        if (result.data) {
            this.config = result.data;
            this.resetDraft();
        } else if (result.error) {
            this.toast('Error', mensajeError(result.error, 'No se pudo leer la configuración.'), 'error');
        }
    }

    @wire(getIntegrations)
    wiredInt(result) {
        this.wiredIntegrations = result;
        if (result.data) {
            this.integrations = Object.fromEntries(result.data.map((r) => [r.Name, r]));
        }
    }

    @wire(getTicketCounts)
    wiredCnt(result) {
        this.wiredCounts = result;
        if (result.data) {
            this.counts = result.data;
        }
    }

    resetDraft() {
        const { umbral, modelo, autoEscalado } = this.config;
        this.draft = { umbral, modelo, autoEscalado };
    }

    // ---------- Pipeline ----------
    get isDirty() {
        const c = this.config || {};
        const d = this.draft;
        return d.umbral !== c.umbral || d.modelo !== c.modelo || d.autoEscalado !== c.autoEscalado;
    }

    get isPristine() {
        return !this.isDirty || this.saving;
    }

    get umbralTexto() {
        return this.draft.autoEscalado
            ? UMBRAL_TEXTO[this.draft.umbral]
            : 'Auto-escalado desactivado: todos los bugs y mejoras van a modo asistido, sea cual sea el score.';
    }

    get escala() {
        return [1, 2, 3, 4, 5].map((n) => {
            const asistido = !this.draft.autoEscalado || n >= this.draft.umbral;
            return {
                n,
                label: asistido ? 'Asistido' : 'Autónomo',
                css: asistido ? 'c-scale__item c-scale__item_assisted' : 'c-scale__item'
            };
        });
    }

    get modelos() {
        return MODELOS.map((m) => {
            const selected = m.value === this.draft.modelo;
            return {
                ...m,
                pressed: String(selected),
                css: selected ? 'c-choice c-choice_selected' : 'c-choice'
            };
        });
    }

    handleUmbral(event) {
        this.draft = { ...this.draft, umbral: Number(event.target.value) };
    }

    handleModelo(event) {
        this.draft = { ...this.draft, modelo: event.currentTarget.dataset.value };
    }

    handleAuto(event) {
        this.draft = { ...this.draft, autoEscalado: event.target.checked };
    }

    handleDescartar() {
        this.resetDraft();
    }

    async handleGuardar() {
        this.saving = true;
        try {
            await saveConfig({ ...this.draft });
            this.toast('Configuración guardada', 'El próximo triage usará estos valores.', 'success');
            await refreshApex(this.wiredConfig);
        } catch (e) {
            this.toast('Error', mensajeError(e, 'No se pudo guardar la configuración.'), 'error');
        } finally {
            this.saving = false;
        }
    }

    // ---------- Salud ----------
    get github() {
        const r = this.integrations.GitHub || {};
        const estado = {
            ok: { label: 'Conectado', dot: 'c-dot c-dot_ok', pill: 'c-pill c-pill_done' },
            error: { label: 'Error de conexión', dot: 'c-dot c-dot_error', pill: 'c-pill c-pill_error' }
        }[r.Last_Test_Status__c] || { label: 'Sin probar', dot: 'c-dot', pill: 'c-pill c-pill_new' };
        return { ...estado, fecha: r.Last_Test_Date__c ? new Date(r.Last_Test_Date__c).getTime() : null };
    }

    get kpis() {
        const total = ESTADOS.reduce((s, e) => s + (this.counts[e.value] || 0), 0);
        const resueltos = this.counts[RESUELTO] || 0;
        return [
            { key: 'total', label: 'Tickets', value: total },
            { key: 'abiertos', label: 'Abiertos', value: total - resueltos },
            { key: 'respuesta', label: 'Esperan al usuario', value: this.counts[RESPUESTA_PROPUESTA] || 0 },
            { key: 'resueltos', label: 'Resueltos', value: resueltos }
        ];
    }

    get estadoRows() {
        const max = Math.max(1, ...ESTADOS.map((e) => this.counts[e.value] || 0));
        return ESTADOS.map((e) => {
            const count = this.counts[e.value] || 0;
            return { ...e, count, barStyle: `width: ${Math.round((count / max) * 100)}%` };
        });
    }

    handleRefreshHealth() {
        refreshApex(this.wiredCounts);
        refreshApex(this.wiredIntegrations);
    }

    async handleTest() {
        this.testing = true;
        try {
            const r = await testGitHubConnection();
            this.toast(r.ok ? 'GitHub conectado' : 'Fallo de conexión', r.mensaje, r.ok ? 'success' : 'error');
            await refreshApex(this.wiredIntegrations);
        } catch (e) {
            this.toast('Error', mensajeError(e, 'No se pudo probar la conexión.'), 'error');
        } finally {
            this.testing = false;
        }
    }

    // ---------- Integraciones ----------
    get integrationCards() {
        return INTEGRACIONES.map((i) => {
            if (i.name === 'GitHub') {
                return {
                    ...i,
                    isGitHub: true,
                    status: this.github.label,
                    pill: this.github.pill,
                    summary: this.config ? `${this.config.repositorio} · label ${this.config.label}` : ''
                };
            }
            const saved = this.savedConfig(i.name);
            const configured = Object.keys(saved).length > 0;
            return {
                ...i,
                isGitHub: false,
                status: configured ? 'Configurada' : 'Disponible',
                pill: configured ? 'c-pill c-pill_review' : 'c-pill c-pill_new',
                summary: Object.values(saved).join(' · ')
            };
        });
    }

    get editingMeta() {
        return INTEGRACIONES.find((i) => i.name === this.editing);
    }

    get editingFields() {
        return this.editingMeta.fields.map((f) => ({ ...f, type: f.type || 'text', value: this.form[f.key] || '' }));
    }

    savedConfig(name) {
        const r = this.integrations[name];
        try {
            return r && r.Config_JSON__c ? JSON.parse(r.Config_JSON__c) : {};
        } catch (e) {
            return {};
        }
    }

    handleConfigure(event) {
        this.editing = event.currentTarget.dataset.name;
        this.form = this.savedConfig(this.editing);
    }

    handleFormField(event) {
        this.form = { ...this.form, [event.target.dataset.key]: event.target.value };
    }

    handleCancelIntegration() {
        this.editing = null;
    }

    async handleSaveIntegration() {
        const inputs = [...this.template.querySelectorAll('.c-int-editor lightning-input')];
        if (!inputs.every((i) => i.reportValidity())) {
            return;
        }
        this.saving = true;
        try {
            await saveIntegration({ tipo: this.editing, configJson: JSON.stringify(this.form) });
            this.toast('Integración guardada', `${this.editing}: datos guardados (sin credenciales).`, 'success');
            this.editing = null;
            await refreshApex(this.wiredIntegrations);
        } catch (e) {
            this.toast('Error', mensajeError(e, 'No se pudo guardar la integración.'), 'error');
        } finally {
            this.saving = false;
        }
    }

    toast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
