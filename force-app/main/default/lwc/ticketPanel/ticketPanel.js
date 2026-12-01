import { LightningElement, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import createTicket from '@salesforce/apex/TicketController.createTicket';
import getMyTickets from '@salesforce/apex/TicketController.getMyTickets';
import closeTicket from '@salesforce/apex/TicketController.closeTicket';
import rejectProposedAnswer from '@salesforce/apex/TicketController.rejectProposedAnswer';

const MAX_FILE_BYTES = 3 * 1024 * 1024;
const INITIAL_LIMIT = 10;
const REFRESH_MS = 15000;

const STATUS_BADGE = {
    New: 'badge badge_new',
    'In Progress': 'badge badge_progress',
    'Answer Proposed': 'badge badge_answer',
    'PR Open': 'badge badge_propen',
    'Deployed (DEV)': 'badge badge_deployed',
    'Promoted (UAT)': 'badge badge_promoted',
    Done: 'badge badge_done'
};

const STATUS_LABEL = {
    New: 'Recibido',
    'In Progress': 'En revisión',
    'Answer Proposed': 'Respuesta propuesta',
    'PR Open': 'En desarrollo',
    'Deployed (DEV)': 'En pruebas',
    'Promoted (UAT)': 'Validando',
    Done: 'Resuelto'
};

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

    resolutionTypeOptions = [
        { label: '🔧 Ajuste de datos', value: 'Ajuste de datos' },
        { label: '✅ Sin acción requerida', value: 'Sin acción requerida' },
        { label: '💻 Requiere desarrollo', value: 'Requiere desarrollo' }
    ];
    wiredTickets;
    @track rows = [];
    filterType = '';
    filterStatus = '';
    searchText = '';
    showAll = false;

    typeOptions = [
        { label: 'Incidencia', value: 'Incidencia' },
        { label: 'Propuesta de mejora', value: 'Mejora' }
    ];

    filterTypeOptions = [
        { label: 'Todos los tipos', value: '' },
        { label: '🐞 Incidencias', value: 'Incidencia' },
        { label: '✨ Mejoras', value: 'Mejora' }
    ];

    filterStatusOptions = [
        { label: 'Todos los estados', value: '' },
        { label: 'Recibido', value: 'New' },
        { label: 'En revisión', value: 'In Progress' },
        { label: 'Respuesta propuesta', value: 'Answer Proposed' },
        { label: 'En desarrollo', value: 'PR Open' },
        { label: 'En pruebas', value: 'Deployed (DEV)' },
        { label: 'Validando', value: 'Promoted (UAT)' },
        { label: 'Resuelto', value: 'Done' }
    ];

    objectOptions = [
        { label: 'Asegurado', value: 'Account' },
        { label: 'Póliza', value: 'Poliza__c' },
        { label: 'Siniestro', value: 'Siniestro__c' },
        { label: 'Acción comercial', value: 'Accion_Comercial__c' },
        { label: 'Mediador', value: 'Mediador__c' }
    ];

    get canAddAffected() {
        return !this.pendingRecordId;
    }

    get hasAffected() {
        return this.affectedRecords.length > 0;
    }

    get stepRows() {
        return this.steps.map((s, i) => ({ key: s.key, value: s.value, number: i + 1 }));
    }

    get isIncident() {
        return this.ticketType === 'Incidencia';
    }

    get descriptionLabel() {
        return this.isIncident ? 'Descripción del problema' : 'Descripción / objetivo';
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
            result = result.filter((t) => (t.Summary__c || '').toLowerCase().includes(q));
        }
        return result;
    }

    get hasTickets() {
        return this.filteredRows.length > 0;
    }

    get ticketCount() {
        return this.filteredRows.length;
    }

    get visibleRows() {
        const rows = this.filteredRows;
        return this.showAll ? rows : rows.slice(0, INITIAL_LIMIT);
    }

    get hasMore() {
        return !this.showAll && this.filteredRows.length > INITIAL_LIMIT;
    }

    get hiddenCount() {
        return Math.max(0, this.filteredRows.length - INITIAL_LIMIT);
    }

    get showMoreLabel() {
        return `Ver todos (${this.filteredRows.length})`;
    }

    get tickets() {
        return this.visibleRows.map((t) => ({
            ...t,
            recordUrl: `/lightning/r/Dev_Request__c/${t.Id}/view`,
            typeLabel: t.Type__c === 'Mejora' ? 'Propuesta de mejora' : t.Type__c,
            typeIcon: t.Type__c === 'Mejora' ? '✨' : '🐞',
            statusLabel: STATUS_LABEL[t.Status__c] || t.Status__c,
            badgeClass: STATUS_BADGE[t.Status__c] || 'badge badge_new',
            createdLabel: t.CreatedDate
                ? new Intl.DateTimeFormat('es-ES', {
                      day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit'
                  }).format(new Date(t.CreatedDate))
                : '',
            hasIssue: !!t.GitHub_URL__c,
            // Validando (UAT): quien abrió el ticket confirma y lo resuelve.
            canClose: ['New', 'In Progress', 'Promoted (UAT)'].includes(t.Status__c),
            isAnswerProposed: t.Status__c === 'Answer Proposed',
            isClosing: t.Id === this.closingId
        }));
    }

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
        const key = Number(event.target.dataset.key);
        const remaining = this.steps.filter((s) => s.key !== key);
        this.steps = remaining.length ? remaining : [{ key: ++this.stepSeq, value: '' }];
    }

    get stepsAsText() {
        return this.steps
            .map((s) => (s.value || '').trim())
            .filter((v) => v)
            .map((v, i) => `${i + 1}. ${v}`)
            .join('\n');
    }

    handleObjectChange(event) {
        this.affectedObject = event.detail.value;
        this.clearPicker();
    }

    handleRecordSelect(event) {
        this.pendingRecordId = event.detail.recordId || null;
        if (this.pendingRecordId) {
            try {
                const picker = event.target;
                const rec = picker.getSelectedRecord && picker.getSelectedRecord();
                this.pendingLabel = (rec && (rec.label || rec.title || rec.name)) || this.pendingRecordId;
            } catch (e) {
                this.pendingLabel = this.pendingRecordId;
            }
        } else {
            this.pendingLabel = '';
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
        const key = event.target.dataset.key;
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

    openFileDialog() {
        const input = this.template.querySelector('input.hidden-file');
        if (input) {
            input.click();
        }
    }

    removeFile() {
        this.fileName = '';
        this.fileBase64 = '';
        const input = this.template.querySelector('input.hidden-file');
        if (input) {
            input.value = null;
        }
    }

    handleFile(event) {
        const file = event.target.files && event.target.files[0];
        if (!file) {
            this.fileName = '';
            this.fileBase64 = '';
            return;
        }
        if (file.size > MAX_FILE_BYTES) {
            this.toast('Archivo demasiado grande', 'El máximo es 3 MB.', 'warning');
            event.target.value = null;
            return;
        }
        this.fileName = file.name;
        const reader = new FileReader();
        reader.onload = () => {
            this.fileBase64 = reader.result.split(',')[1];
        };
        reader.readAsDataURL(file);
    }

    async handleCreate() {
        if (!this.title) {
            this.toast('Falta el título', 'Escribe un título para el ticket.', 'warning');
            return;
        }
        this.isSubmitting = true;
        try {
            const input = {
                title: this.title,
                description: this.description,
                ticketType: this.ticketType,
                affectedRecords: this.isIncident
                    ? this.affectedRecords.map((r) => ({
                          objectApiName: r.objectApiName,
                          objectLabel: r.objectLabel,
                          recordId: r.recordId,
                          label: r.label
                      }))
                    : null,
                stepsToReproduce: this.isIncident ? this.stepsAsText : null,
                expectedResult: this.isIncident ? this.expectedResult : null,
                acceptanceCriteria: this.isIncident ? null : this.acceptanceCriteria,
                fileName: this.isIncident ? this.fileName : null,
                fileBase64: this.isIncident ? this.fileBase64 : null
            };
            const rec = await createTicket({ input });
            this.toast('Ticket creado', `${rec.Name}: issue de GitHub abierto.`, 'success');
            this.resetForm();
            await refreshApex(this.wiredTickets);
        } catch (e) {
            const msg = (e && e.body && e.body.message) || 'No se pudo crear el ticket.';
            this.toast('Error', msg, 'error');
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
        this.fileName = '';
        this.fileBase64 = '';
        const fileInput = this.template.querySelector('input[type="file"]');
        if (fileInput) {
            fileInput.value = null;
        }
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

    handleShowAll() {
        this.showAll = true;
    }

    handleRefresh() {
        refreshApex(this.wiredTickets);
    }

    openClose(event) {
        this.closingId = event.target.dataset.id;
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
        const ticketId = event.target.dataset.id;
        try {
            await closeTicket({ ticketId, resolutionType: this.resolutionType, resolutionNote: this.resolutionNote });
            this.toast('Ticket cerrado', 'Resolución registrada e issue cerrado en GitHub.', 'success');
            this.closingId = null;
            await refreshApex(this.wiredTickets);
        } catch (e) {
            const msg = (e && e.body && e.body.message) || 'No se pudo cerrar el ticket.';
            this.toast('Error', msg, 'error');
        }
    }

    async handleAcceptAnswer(event) {
        const ticketId = event.target.dataset.id;
        const row = (this.rows || []).find((r) => r.Id === ticketId);
        try {
            await closeTicket({
                ticketId,
                resolutionType: 'Sin acción requerida',
                resolutionNote: row ? row.Resolution__c : null
            });
            this.toast('Ticket resuelto', 'Gracias por confirmar. El ticket se ha cerrado.', 'success');
            await refreshApex(this.wiredTickets);
        } catch (e) {
            const msg = (e && e.body && e.body.message) || 'No se pudo cerrar el ticket.';
            this.toast('Error', msg, 'error');
        }
    }

    async handleRejectAnswer(event) {
        const ticketId = event.target.dataset.id;
        try {
            await rejectProposedAnswer({ ticketId });
            this.toast('Reabierto', 'Hemos devuelto el ticket al equipo para revisarlo de nuevo.', 'info');
            await refreshApex(this.wiredTickets);
        } catch (e) {
            const msg = (e && e.body && e.body.message) || 'No se pudo reabrir el ticket.';
            this.toast('Error', msg, 'error');
        }
    }

    toast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
