public with sharing class PaymentController {

    private static String STRIPE_API = 'https://api.stripe.com/v1/payment_intents';

    @AuraEnabled
    public static String createPaymentIntent(Decimal amount, String currency) {
        try {
            // Retrieve Stripe key from metadata
            Stripe_Keys__mdt config = [SELECT API_Key__c FROM Stripe_Keys__mdt LIMIT 1];

            HttpRequest req = new HttpRequest();
            req.setEndpoint(STRIPE_API);
            req.setMethod('POST');
            req.setHeader('Authorization', 'Bearer ' + config.API_Key__c);
            req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            req.setBody('amount=' + (amount * 100).intValue() + '&currency=' + currency);

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                Map<String, Object> response = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                return (String) response.get('client_secret');
            } else {
                return 'Error: ' + res.getBody();
            }
        } catch (Exception e) {
            return 'Error: ' + e.getMessage();
        }
    }
}
