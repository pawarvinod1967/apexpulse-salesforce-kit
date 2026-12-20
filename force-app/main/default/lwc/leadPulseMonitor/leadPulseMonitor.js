import { LightningElement, wire } from 'lwc';
import getRecentPulseLeads from '@salesforce/apex/ApexPulseWebhook.getRecentPulseLeads';

const COLUMNS = [
    { label: 'Lead Name', fieldName: 'Name' },
    { label: 'Company', fieldName: 'Company' },
    { label: 'Source', fieldName: 'LeadSource' },
    { label: 'Priority', fieldName: 'Rating' },
    { label: 'Est. Value', fieldName: 'AnnualRevenue', type: 'currency' }
];

export default class LeadPulseMonitor extends LightningElement {
    columns = COLUMNS;
    leads = [];

    @wire(getRecentPulseLeads)
    wiredLeads({ data }) {
        if (data) {
            this.leads = data;
        }
    }
}