import { LightningElement, track } from 'lwc';

import createTrip from '@salesforce/apex/TripManager.createTrip';
import deleteTrip from '@salesforce/apex/TripManager.deleteTrip';

/**
 * Création / suppression d'un voyage de groupe (Trip__c).
 * Modèle : Trip Name (auto-numéro), Status, Destination, dates de début et de fin,
 * nombre de participants, coût total.
 */
export default class TripManager extends LightningElement {

    @track accountId;
    @track destination = '';
    @track startDate;
    @track endDate;
    @track numberOfParticipants;
    @track totalCost;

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

    // Les champs lightning-input portent un attribut name identique à la propriété
    handleInputChange(event) {
        this[event.target.name] = event.target.value;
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

            if (!this.destination || !this.destination.trim()) {
                throw new Error('Veuillez saisir la destination.');
            }

            if (!this.startDate || !this.endDate) {
                throw new Error('Veuillez renseigner les dates.');
            }

            if (this.endDate <= this.startDate) {
                throw new Error(
                    'La date de fin doit être postérieure à la date de début.'
                );
            }

            const participants = Number(this.numberOfParticipants);

            if (!Number.isInteger(participants) || participants <= 0) {
                throw new Error(
                    'Le nombre de participants doit être un entier positif.'
                );
            }

            const cost = this.totalCost === undefined || this.totalCost === ''
                ? null
                : Number(this.totalCost);

            if (cost !== null && (!Number.isFinite(cost) || cost < 0)) {
                throw new Error('Le coût total ne peut pas être négatif.');
            }

            this.isLoading = true;

            // Appel Apex
            const result = await createTrip({

                accountId: this.accountId,
                destination: this.destination,
                startDate: this.startDate,
                endDate: this.endDate,
                numberOfParticipants: participants,
                totalCost: cost

            });

            // Résultat
            this.createdTripId = result.Id;

            this.message =
                'Voyage créé avec succès : ' + result.Name;

            // Réinitialisation du formulaire
            this.destination = '';
            this.startDate = null;
            this.endDate = null;
            this.numberOfParticipants = null;
            this.totalCost = null;
            this.accountId = null;

        } catch (err) {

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

            this.isLoading = true;

            await deleteTrip({
                tripId: this.createdTripId
            });

            this.message = 'Voyage supprimé avec succès.';

            this.createdTripId = null;

        } catch (err) {

            this.error =
                err.body?.message ||
                err.message ||
                'Erreur lors de la suppression.';

        } finally {

            this.isLoading = false;

        }
    }

}
