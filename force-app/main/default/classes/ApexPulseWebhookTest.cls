@IsTest
private class ApexPulseWebhookTest {
    @IsTest
    static void testWebhookIngestAndQuery() {
        ApexPulseWebhook.WebhookPayload payload = new ApexPulseWebhook.WebhookPayload();
        payload.firstName = 'Aarav';
        payload.lastName = 'Mehta';
        payload.company = 'FinStack Solutions';
        payload.email = 'aarav@finstack.io';
        payload.source = 'Stripe';
        payload.dealValue = 65000;

        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/apexpulse/v1/ingest/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(payload));
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        String res = ApexPulseWebhook.ingestLead();
        List<Lead> leads = ApexPulseWebhook.getRecentPulseLeads();
        Test.stopTest();

        System.assert(res.contains('"rating":"Hot"'), 'High value Stripe lead should be Hot');
        System.assertEquals(1, leads.size(), 'One pulse lead should be inserted');
    }
}