@RestResource(urlMapping='/apexpulse/v1/ingest/*')
global with sharing class ApexPulseWebhook {
    global class WebhookPayload {
        public String firstName;
        public String lastName;
        public String company;
        public String email;
        public String source;
        public Decimal dealValue;
    }

    @HttpPost
    global static String ingestLead() {
        RestRequest req = RestContext.request;
        WebhookPayload data = (WebhookPayload) JSON.deserialize(req.requestBody.toString(), WebhookPayload.class);
        Integer score = calculateIntentScore(data.dealValue, data.source);
        String priority = score >= 80 ? 'Hot' : (score >= 50 ? 'Warm' : 'Cold');

        Lead newLead = new Lead(
            FirstName = data.firstName,
            LastName = String.isBlank(data.lastName) ? 'Inbound Prospect' : data.lastName,
            Company = String.isBlank(data.company) ? 'Enterprise Account' : data.company,
            Email = data.email,
            LeadSource = String.isBlank(data.source) ? 'Web' : data.source,
            Rating = priority,
            AnnualRevenue = data.dealValue,
            Description = 'ApexPulse Intent Score: ' + score + '/100 | Auto-routed via Webhook'
        );
        insert newLead;
        return JSON.serialize(new Map<String, Object>{
            'status' => 'success',
            'leadId' => newLead.Id,
            'intentScore' => score,
            'rating' => priority
        });
    }

    @AuraEnabled(cacheable=true)
    public static List<Lead> getRecentPulseLeads() {
        return [
            SELECT Id, Name, Company, Email, LeadSource, Rating, AnnualRevenue, CreatedDate
            FROM Lead
            WHERE Description LIKE 'ApexPulse%'
            ORDER BY CreatedDate DESC
            LIMIT 25
        ];
    }

    public static Integer calculateIntentScore(Decimal dealValue, String source) {
        Integer score = 35;
        if (dealValue != null) {
            if (dealValue >= 50000) score += 45;
            else if (dealValue >= 15000) score += 25;
            else if (dealValue > 0) score += 10;
        }
        if (source == 'Stripe' || source == 'Partner Referral') score += 20;
        else if (source == 'WhatsApp' || source == 'Web') score += 10;
        return Math.min(score, 100);
    }
}