import { LightningElement, track } from 'lwc';

import createTrip from '@salesforce/apex/TripManager.createTrip';
import deleteTrip from '@salesforce/apex/TripManager.deleteTrip';

export default class TripManager extends LightningElement {

    @track accountId;
    @track tripName = '';
    @track startDate;
    @track endDate;
    @track description = '';
    @track discountPercent = 0;

    @track message;
    @track error;

    isLoading = false;
    createdTripId;


    // =========================
    // HANDLERS
    // =========================

    handleAccountChange(event) {
        this.accountId = event.detail.recordId;
    }

    handleNameChange(event) {
        this.tripName = event.target.value;
    }

    handleStartDateChange(event) {
        this.startDate = event.target.value;
    }

    handleEndDateChange(event) {
        this.endDate = event.target.value;
    }

    handleDiscountChange(event) {
        this.discountPercent = event.target.value;
    }

    handleDescriptionChange(event) {
        this.description = event.target.value;
    }


    // =========================
    // CREATE TRIP
    // =========================

    async createTripHandler() {

        this.message = null;
        this.error = null;

        if (this.isLoading) {
            return;
        }

        try {

            // Vérification des champs
            if (!this.accountId) {
                throw new Error('Veuillez sélectionner un compte.');
            }

            if (!this.tripName.trim()) {
                throw new Error('Veuillez saisir le nom du voyage.');
            }

            if (!this.startDate || !this.endDate) {
                throw new Error('Veuillez renseigner les dates.');
            }

            if (this.endDate < this.startDate) {
                throw new Error(
                    'La date de fin doit être après la date de début.'
                );
            }

            const discount = Number(this.discountPercent);

            if (!Number.isFinite(discount) || discount < 0 || discount > 100) {
                throw new Error(
                    'La réduction doit être comprise entre 0 et 100.'
                );
            }

            this.isLoading = true;

            // Appel Apex
            const result = await createTrip({

                accountId: this.accountId,
                name: this.tripName,
                startDate: this.startDate,
                endDate: this.endDate,
                description: this.description,
                discountPercent: discount

            });

            // Résultat
            this.createdTripId = result.Id;

            this.message =
                'Voyage créé avec succès : ' + result.Trip_Title__c;

            // Réinitialisation du formulaire
            this.tripName = '';
            this.startDate = null;
            this.endDate = null;
            this.description = '';
            this.discountPercent = 0;
            this.accountId = null;

        } catch (err) {

            console.error('Erreur création voyage : ', err);

            this.error =
                err.body?.message ||
                err.message ||
                'Erreur lors de la création du voyage.';

        } finally {

            this.isLoading = false;

        }
    }


    // =========================
    // DELETE TRIP
    // =========================

    async deleteTripHandler() {

        this.message = null;
        this.error = null;

        try {

            if (!this.createdTripId) {
                throw new Error('Aucun voyage à supprimer.');
            }

            await deleteTrip({
                tripId: this.createdTripId
            });

            this.message = 'Voyage supprimé avec succès.';

            this.createdTripId = null;

        } catch (err) {

            console.error('Erreur suppression : ', err);

            this.error =
                err.body?.message ||
                err.message ||
                'Erreur lors de la suppression.';

        }
    }

}