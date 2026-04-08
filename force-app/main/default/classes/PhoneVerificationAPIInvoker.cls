public class PhoneVerificationAPIInvoker {
    @InvocableMethod(Label='Verify Mobile Number' description='Makes API Call to veriPhone API')
    public static List<Boolean> verifyPhoneNumber(List<String> phoneNumber){
        Veriphone.phoneResponse mobileNumberResponse = Veriphone.verifyphone(phoneNumber[0]);
        // Convert the string to boolean using string comparison
        Boolean isValid = String.valueOf(mobileNumberResponse.phone_valid).toLowerCase() == 'true';
        return new List<Boolean>{isValid};
    }
}