import { LightningElement, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import createTicket from '@salesforce/apex/TicketController.createTicket';
import getMyTickets from '@salesforce/apex/TicketController.getMyTickets';
import closeTicket from '@salesforce/apex/TicketController.closeTicket';
import { ESTADOS, RESPUESTA_PROPUESTA, estado, tipoTicket, mensajeError } from 'c/ayenticUi';

const MAX_FILE_BYTES = 3 * 1024 * 1024;
const INITIAL_LIMIT = 10;
const REFRESH_MS = 15000;
// Recibido / En revisión / Validando (UAT): quien abrió el ticket puede cerrarlo con su resolución.
const CERRABLES = ['New', 'In Progress', 'Promoted (UAT)'];

const TIPOS = [
    { value: 'Incidencia', title: 'Incidencia', desc: 'Algo no funciona como debería.' },
    { value: 'Mejora', title: 'Propuesta de mejora', desc: 'Una funcionalidad nueva o un cambio.' }
];

export default class TicketPanel extends LightningElement {
    title = '';
    description = '';
    ticketType = 'Incidencia';
    affectedObject = 'Account';
    pendingRecordId = null;
    pendingLabel = '';
    @track affectedRecords = [];
    @track steps = [{ key: 1, value: '' }];
    stepSeq = 1;
    expectedResult = '';
    acceptanceCriteria = '';
    fileName = '';
    fileBase64 = '';
    isSubmitting = false;
    closingId = null;
    resolutionType = 'Ajuste de datos';
    resolutionNote = '';
    wiredTickets;
    @track rows = [];
    filterType = '';
    filterStatus = '';
    searchText = '';
    showAll = false;

    resolutionTypeOptions = [
        { label: 'Ajuste de datos', value: 'Ajuste de datos' },
        { label: 'Sin acción requerida', value: 'Sin acción requerida' },
        { label: 'Requiere desarrollo', value: 'Requiere desarrollo' }
    ];

    filterTypeOptions = [
        { label: 'Todos los tipos', value: '' },
        { label: 'Incidencias', value: 'Incidencia' },
        { label: 'Mejoras', value: 'Mejora' }
    ];

    filterStatusOptions = [{ label: 'Todos los estados', value: '' }, ...ESTADOS];

    objectOptions = [
        { label: 'Asegurado', value: 'Account' },
        { label: 'Póliza', value: 'Poliza__c' },
        { label: 'Siniestro', value: 'Siniestro__c' },
        { label: 'Acción comercial', value: 'Accion_Comercial__c' },
        { label: 'Mediador', value: 'Mediador__c' }
    ];

    // ---------- Formulario ----------
    get typeChoices() {
        return TIPOS.map((t) => {
            const selected = t.value === this.ticketType;
            const tipo = tipoTicket(t.value);
            return {
                ...t,
                icon: tipo.icon,
                iconCss: tipo.css,
                pressed: String(selected),
                css: selected ? 'c-choice c-choice_selected' : 'c-choice'
            };
        });
    }

    get isIncident() {
        return this.ticketType === 'Incidencia';
    }

    get descriptionLabel() {
        return this.isIncident ? 'Descripción del problema' : 'Descripción y objetivo';
    }

    get canAddAffected() {
        return !this.pendingRecordId;
    }

    get hasAffected() {
        return this.affectedRecords.length > 0;
    }

    get stepRows() {
        return this.steps.map((s, i) => ({
            key: s.key,
            value: s.value,
            number: i + 1,
            label: `Paso ${i + 1}`,
            removeLabel: `Quitar paso ${i + 1}`
        }));
    }

    get stepsAsText() {
        return this.steps
            .map((s) => (s.value || '').trim())
            .filter((v) => v)
            .map((v, i) => `${i + 1}. ${v}`)
            .join('\n');
    }

    handleTypeSelect(event) {
        this.ticketType = event.currentTarget.dataset.value;
    }

    handleChange(event) {
        this[event.target.name] = event.target.value;
    }

    handleStepChange(event) {
        const key = Number(event.target.dataset.key);
        const val = event.target.value;
        this.steps = this.steps.map((s) => (s.key === key ? { ...s, value: val } : s));
    }

    addStep() {
        this.stepSeq += 1;
        this.steps = [...this.steps, { key: this.stepSeq, value: '' }];
    }

    removeStep(event) {
        const key = Number(event.currentTarget.dataset.key);
        const remaining = this.steps.filter((s) => s.key !== key);
        this.steps = remaining.length ? remaining : [{ key: ++this.stepSeq, value: '' }];
    }

    handleObjectChange(event) {
        this.affectedObject = event.detail.value;
        this.clearPicker();
    }

    handleRecordSelect(event) {
        this.pendingRecordId = event.detail.recordId || null;
        this.pendingLabel = this.pendingRecordId;
        if (this.pendingRecordId) {
            try {
                const rec = event.target.getSelectedRecord && event.target.getSelectedRecord();
                this.pendingLabel = (rec && (rec.label || rec.title || rec.name)) || this.pendingRecordId;
            } catch (e) {
                this.pendingLabel = this.pendingRecordId;
            }
        }
    }

    handleAddAffected() {
        if (!this.pendingRecordId) {
            return;
        }
        if (this.affectedRecords.some((r) => r.recordId === this.pendingRecordId)) {
            this.toast('Ya añadido', 'Ese registro ya está en la lista.', 'warning');
            this.clearPicker();
            return;
        }
        const opt = this.objectOptions.find((o) => o.value === this.affectedObject) || {};
        const objLabel = opt.label || this.affectedObject;
        this.affectedRecords = [
            ...this.affectedRecords,
            {
                key: `${this.affectedObject}:${this.pendingRecordId}`,
                objectApiName: this.affectedObject,
                objectLabel: objLabel,
                recordId: this.pendingRecordId,
                label: this.pendingLabel,
                display: `${objLabel}: ${this.pendingLabel}`
            }
        ];
        this.clearPicker();
    }

    handleRemoveAffected(event) {
        const key = event.target.name;
        this.affectedRecords = this.affectedRecords.filter((r) => r.key !== key);
    }

    clearPicker() {
        this.pendingRecordId = null;
        this.pendingLabel = '';
        const picker = this.template.querySelector('lightning-record-picker');
        if (picker && picker.clearSelection) {
            picker.clearSelection();
        }
    }

    handleFile(event) {
        const file = event.target.files && event.target.files[0];
        if (!file) {
            return;
        }
        if (file.size > MAX_FILE_BYTES) {
            this.toast('Archivo demasiado grande', 'El máximo es 3 MB.', 'warning');
            return;
        }
        this.fileName = file.name;
        const reader = new FileReader();
        reader.onload = () => {
            this.fileBase64 = reader.result.split(',')[1];
        };
        reader.readAsDataURL(file);
    }

    removeFile() {
        this.fileName = '';
        this.fileBase64 = '';
    }

    async handleCreate() {
        const titulo = this.template.querySelector('lightning-input[data-id="title"]');
        if (!titulo.reportValidity()) {
            return;
        }
        this.isSubmitting = true;
        try {
            const inc = this.isIncident;
            const input = {
                title: this.title,
                description: this.description,
                ticketType: this.ticketType,
                affectedRecords: inc
                    ? this.affectedRecords.map(({ objectApiName, objectLabel, recordId, label }) => ({
                          objectApiName,
                          objectLabel,
                          recordId,
                          label
                      }))
                    : null,
                stepsToReproduce: inc ? this.stepsAsText : null,
                expectedResult: inc ? this.expectedResult : null,
                acceptanceCriteria: inc ? null : this.acceptanceCriteria,
                fileName: inc ? this.fileName : null,
                fileBase64: inc ? this.fileBase64 : null
            };
            const rec = await createTicket({ input });
            this.toast('Ticket creado', `${rec.Name}: issue de GitHub abierto. La IA lo está analizando.`, 'success');
            this.resetForm();
            await refreshApex(this.wiredTickets);
        } catch (e) {
            this.toast('Error', mensajeError(e, 'No se pudo crear el ticket.'), 'error');
        } finally {
            this.isSubmitting = false;
        }
    }

    resetForm() {
        this.title = '';
        this.description = '';
        this.affectedRecords = [];
        this.clearPicker();
        this.stepSeq += 1;
        this.steps = [{ key: this.stepSeq, value: '' }];
        this.expectedResult = '';
        this.acceptanceCriteria = '';
        this.removeFile();
    }

    // ---------- Mis tickets ----------
    @wire(getMyTickets)
    wired(result) {
        this.wiredTickets = result;
        if (result.data) {
            this.rows = result.data;
        }
    }

    // Los workflows de GitHub cambian el estado del ticket: refresco periódico de la lista.
    // ponytail: sondeo cada 15 s; un Platform Event + empApi si hiciera falta tiempo real.
    refreshTimer;

    connectedCallback() {
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        this.refreshTimer = setInterval(() => refreshApex(this.wiredTickets), REFRESH_MS);
    }

    disconnectedCallback() {
        clearInterval(this.refreshTimer);
    }

    get filteredRows() {
        let result = this.rows || [];
        if (this.filterType) {
            result = result.filter((t) => t.Type__c === this.filterType);
        }
        if (this.filterStatus) {
            result = result.filter((t) => t.Status__c === this.filterStatus);
        }
        if (this.searchText) {
            const q = this.searchText.toLowerCase();
            result = result.filter(
                (t) => (t.Summary__c || '').toLowerCase().includes(q) || (t.Name || '').toLowerCase().includes(q)
            );
        }
        return result;
    }

    get hasTickets() {
        return this.filteredRows.length > 0;
    }

    get ticketCount() {
        return this.filteredRows.length;
    }

    get hasFilters() {
        return !!(this.filterType || this.filterStatus || this.searchText);
    }

    get emptyTitle() {
        return this.hasFilters ? 'Ningún ticket coincide con los filtros' : 'Aún no tienes tickets';
    }

    get emptyText() {
        return this.hasFilters
            ? 'Prueba con otro estado, tipo o texto de búsqueda.'
            : 'Crea el primero con el formulario: la IA lo analizará en unos minutos.';
    }

    get hasMore() {
        return !this.showAll && this.filteredRows.length > INITIAL_LIMIT;
    }

    get showMoreLabel() {
        return `Ver todos (${this.filteredRows.length})`;
    }

    get tickets() {
        const rows = this.showAll ? this.filteredRows : this.filteredRows.slice(0, INITIAL_LIMIT);
        return rows.map((t) => {
            const est = estado(t.Status__c);
            const tipo = tipoTicket(t.Type__c);
            return {
                ...t,
                recordUrl: `/lightning/r/Dev_Request__c/${t.Id}/view`,
                tipo,
                statusLabel: est.label,
                pill: est.pill,
                created: t.CreatedDate ? new Date(t.CreatedDate).getTime() : null,
                hasIssue: !!t.GitHub_URL__c,
                canClose: CERRABLES.includes(t.Status__c) && t.Id !== this.closingId,
                isAnswerProposed: t.Status__c === RESPUESTA_PROPUESTA,
                isClosing: t.Id === this.closingId
            };
        });
    }

    handleFilterType(event) {
        this.filterType = event.detail.value;
        this.showAll = false;
    }

    handleFilterStatus(event) {
        this.filterStatus = event.detail.value;
        this.showAll = false;
    }

    handleSearch(event) {
        this.searchText = event.target.value;
        this.showAll = false;
    }

    handleClearFilters() {
        this.filterType = '';
        this.filterStatus = '';
        this.searchText = '';
    }

    handleShowAll() {
        this.showAll = true;
    }

    handleRefresh() {
        refreshApex(this.wiredTickets);
    }

    // Aceptar / rechazar la respuesta propuesta lo hace c-ticket-resolution; aquí solo se refresca la lista.
    handleTicketChange() {
        refreshApex(this.wiredTickets);
    }

    openClose(event) {
        this.closingId = event.currentTarget.dataset.id;
        this.resolutionType = 'Ajuste de datos';
        this.resolutionNote = '';
    }

    cancelClose() {
        this.closingId = null;
    }

    handleResolutionTypeChange(event) {
        this.resolutionType = event.detail.value;
    }

    handleResolutionNoteChange(event) {
        this.resolutionNote = event.target.value;
    }

    async confirmClose(event) {
        const ticketId = event.currentTarget.dataset.id;
        try {
            await closeTicket({ ticketId, resolutionType: this.resolutionType, resolutionNote: this.resolutionNote });
            this.toast('Ticket cerrado', 'Resolución registrada e issue cerrado en GitHub.', 'success');
            this.closingId = null;
            await refreshApex(this.wiredTickets);
        } catch (e) {
            this.toast('Error', mensajeError(e, 'No se pudo cerrar el ticket.'), 'error');
        }
    }

    toast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
