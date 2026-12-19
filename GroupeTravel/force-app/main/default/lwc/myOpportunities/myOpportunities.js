import { LightningElement, wire } from 'lwc';

import { refreshApex } from '@salesforce/apex';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import LightningConfirm from 'lightning/confirm';

import getMyOpportunities from
    '@salesforce/apex/OpportunityManager.getMyOpportunities';

import createOpportunity from
    '@salesforce/apex/OpportunityManager.createOpportunity';

import updateOpportunity from
    '@salesforce/apex/OpportunityManager.updateOpportunity';

import deleteOpportunity from
    '@salesforce/apex/OpportunityManager.deleteOpportunity';

import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';

import OPPORTUNITY_OBJECT from '@salesforce/schema/Opportunity';

import STAGE_FIELD from '@salesforce/schema/Opportunity.StageName';


export default class MyOpportunities extends LightningElement {

    // ==========================================
    // VARIABLES
    // ==========================================

    opportunities = [];

    wiredOpportunitiesResult;

    isLoading = true;

    isSaving = false;

    showModal = false;

    isEditMode = false;

    selectedOpportunityId;

    accountId;

    opportunityName = '';

    stageName = '';

    closeDate = '';

    destination = '';

    startDate = '';

    endDate = '';

    numberOfParticipants;

    stageOptions = [];

    defaultRecordTypeId;

    // ==========================================
    // DATATABLE COLUMNS
    // ==========================================

    columns = [

        {
            label: 'Nom de l’opportunité',
            fieldName: 'Name',
            type: 'text'
        },

        {
            label: 'Compte associé',
            fieldName: 'accountName',
            type: 'text'
        },

        {
            label: 'Étape commerciale',
            fieldName: 'StageName',
            type: 'text'
        },

        {
            label: 'Date de clôture',
            fieldName: 'CloseDate',
            type: 'date-local'
        },

        {
            label: 'Destination',
            fieldName: 'Destination__c',
            type: 'text'
        },

        {
            label: 'Début du voyage',
            fieldName: 'StartDate__c',
            type: 'date-local'
        },

        {
            label: 'Fin du voyage',
            fieldName: 'EndDate__c',
            type: 'date-local'
        },

        {
            label: 'Participants',
            fieldName: 'NumberOfParticipant__c',
            type: 'number'
        },

        {
            label: 'Montant',
            fieldName: 'Amount',
            type: 'currency'
        },

        {
            type: 'action',

            typeAttributes: {

                rowActions: [

                    {
                        label: 'Modifier',
                        name: 'edit'
                    },

                    {
                        label: 'Supprimer',
                        name: 'delete'
                    }

                ]

            }

        }

    ];


    // ==========================================
    // GET OPPORTUNITY OBJECT INFORMATION
    // ==========================================

    @wire(getObjectInfo, {
        objectApiName: OPPORTUNITY_OBJECT
    })

    wiredObjectInfo({ data, error }) {

        if (data) {

            this.defaultRecordTypeId =
                data.defaultRecordTypeId;

        } else if (error) {

            this.showToast(
                'Erreur',
                this.getErrorMessage(error),
                'error'
            );

        }

    }


    // ==========================================
    // GET OPPORTUNITY STAGES
    // ==========================================

    @wire(getPicklistValues, {
        recordTypeId: '$defaultRecordTypeId',
        fieldApiName: STAGE_FIELD
    })

    wiredStageValues({ data, error }) {

        if (data) {

            this.stageOptions = data.values.map(item => ({

                label: item.label,

                value: item.value

            }));

        } else if (error) {

            this.showToast(
                'Erreur',
                this.getErrorMessage(error),
                'error'
            );

        }

    }


    // ==========================================
    // GET MY OPPORTUNITIES
    // ==========================================

    @wire(getMyOpportunities)

    wiredOpportunities(result) {

        this.wiredOpportunitiesResult = result;

        this.isLoading = false;

        const { data, error } = result;

        if (data) {

            this.opportunities = data.map(opp => ({

                ...opp,

                accountName: opp.Account
                    ? opp.Account.Name
                    : ''

            }));

        } else if (error) {

            this.opportunities = [];

            this.showToast(
                'Erreur',
                this.getErrorMessage(error),
                'error'
            );

        }

    }


    // ==========================================
    // GETTERS
    // ==========================================

    get totalOpportunities() {

        return this.opportunities.length;

    }


    get hasOpportunities() {

        return this.opportunities.length > 0;

    }


    // Nombre de participants envoyé à Apex (null si non renseigné)
    get participantsValue() {

        return this.numberOfParticipants === null ||
            this.numberOfParticipants === undefined ||
            this.numberOfParticipants === ''
            ? null
            : Number(this.numberOfParticipants);

    }


    get modalTitle() {

        return this.isEditMode
            ? 'Modifier une opportunité'
            : 'Créer une opportunité';

    }


    // ==========================================
    // OPEN CREATE MODAL
    // ==========================================

    openCreateModal() {

        this.resetForm();

        this.isEditMode = false;

        this.showModal = true;

    }


    // ==========================================
    // CLOSE MODAL
    // ==========================================

    closeModal() {

        this.showModal = false;

        this.resetForm();

    }


    // ==========================================
    // RESET FORM
    // ==========================================

    resetForm() {

        this.accountId = null;

        this.opportunityName = '';

        this.stageName = '';

        this.closeDate = '';

        this.destination = '';

        this.startDate = '';

        this.endDate = '';

        this.numberOfParticipants = null;

        this.selectedOpportunityId = null;

        this.isSaving = false;

    }


    // ==========================================
    // ACCOUNT SELECTION
    // ==========================================

    handleAccountChange(event) {

        this.accountId = event.detail.recordId;

    }


    // ==========================================
    // INPUT CHANGES
    // ==========================================

    handleInputChange(event) {

        const fieldName = event.target.name;

        this[fieldName] = event.target.value;

    }


    // ==========================================
    // SAVE OPPORTUNITY
    // ==========================================

    async handleSave() {

        const inputs = [
            ...this.template.querySelectorAll(
                'lightning-input, lightning-combobox'
            )
        ];

        let isValid = true;

        inputs.forEach(input => {

            if (!input.reportValidity()) {

                isValid = false;

            }

        });

        if (!this.isEditMode && !this.accountId) {

            isValid = false;

            this.showToast(
                'Attention',
                'Veuillez sélectionner un compte.',
                'warning'
            );

        }

        if (!isValid) {

            return;

        }

        this.isSaving = true;

        try {

            if (this.isEditMode) {

                await updateOpportunity({

                    opportunityId: this.selectedOpportunityId,

                    opportunityName: this.opportunityName,

                    stageName: this.stageName,

                    closeDate: this.closeDate,

                    destination: this.destination,

                    startDate: this.startDate,

                    endDate: this.endDate,

                    numberOfParticipants: this.participantsValue

                });

                this.showToast(
                    'Succès',
                    'Opportunité modifiée avec succès.',
                    'success'
                );

            } else {

                await createOpportunity({

                    accountId: this.accountId,

                    opportunityName: this.opportunityName,

                    stageName: this.stageName,

                    closeDate: this.closeDate,

                    destination: this.destination,

                    startDate: this.startDate,

                    endDate: this.endDate,

                    numberOfParticipants: this.participantsValue

                });

                this.showToast(
                    'Succès',
                    'Opportunité créée avec succès.',
                    'success'
                );

            }

            this.closeModal();

            await refreshApex(
                this.wiredOpportunitiesResult
            );

        } catch (error) {

            this.showToast(
                'Erreur',
                this.getErrorMessage(error),
                'error'
            );

        } finally {

            this.isSaving = false;

        }

    }


    // ==========================================
    // ROW ACTIONS
    // ==========================================

    async handleRowAction(event) {

        const actionName = event.detail.action.name;

        const row = event.detail.row;

        if (actionName === 'edit') {

            this.openEditModal(row);

        }

        if (actionName === 'delete') {

            await this.handleDelete(row);

        }

    }


    // ==========================================
    // OPEN EDIT MODAL
    // ==========================================

    openEditModal(row) {

        this.resetForm();

        this.isEditMode = true;

        this.selectedOpportunityId = row.Id;

        this.opportunityName = row.Name;

        this.stageName = row.StageName;

        this.closeDate = row.CloseDate;

        this.destination = row.Destination__c || '';

        this.startDate = row.StartDate__c || '';

        this.endDate = row.EndDate__c || '';

        this.numberOfParticipants = row.NumberOfParticipant__c;

        this.showModal = true;

    }


    // ==========================================
    // DELETE OPPORTUNITY
    // ==========================================

    async handleDelete(row) {

        const confirmed = await LightningConfirm.open({

            message:
                'Voulez-vous vraiment supprimer cette opportunité ?',

            label: 'Confirmation de suppression',

            theme: 'warning'

        });

        if (!confirmed) {

            return;

        }

        this.isLoading = true;

        try {

            await deleteOpportunity({

                opportunityId: row.Id

            });

            this.showToast(
                'Succès',
                'Opportunité supprimée avec succès.',
                'success'
            );

            await refreshApex(
                this.wiredOpportunitiesResult
            );

        } catch (error) {

            this.showToast(
                'Erreur',
                this.getErrorMessage(error),
                'error'
            );

        } finally {

            this.isLoading = false;

        }

    }


    // ==========================================
    // REFRESH OPPORTUNITIES
    // ==========================================

    async handleRefresh() {

        this.isLoading = true;

        try {

            await refreshApex(
                this.wiredOpportunitiesResult
            );

        } catch (error) {

            this.showToast(
                'Erreur',
                this.getErrorMessage(error),
                'error'
            );

        } finally {

            this.isLoading = false;

        }

    }


    // ==========================================
    // TOAST MESSAGE
    // ==========================================

    showToast(title, message, variant) {

        this.dispatchEvent(

            new ShowToastEvent({

                title: title,

                message: message,

                variant: variant

            })

        );

    }


    // ==========================================
    // ERROR HANDLER
    // ==========================================

    getErrorMessage(error) {

        if (error?.body?.message) {

            return error.body.message;

        }

        if (error?.body?.pageErrors?.length) {

            return error.body.pageErrors
                .map(item => item.message)
                .join(', ');

        }

        return error?.message ||
            'Une erreur inattendue est survenue.';

    }

}