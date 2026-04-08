public class AmortizationSchedule {
    
    public class Wrapper{
        @AuraEnabled public decimal interestPaid;
        @AuraEnabled public decimal principalPaid;
        @AuraEnabled public decimal emi;
        @AuraEnabled public decimal principalOutStanding;
        @AuraEnabled public integer index;
        
        public Wrapper(decimal interestPaid,decimal principalPaid,decimal emi, decimal principalOutStanding, integer index){
            this.interestPaid = interestPaid;
            this.principalPaid = principalPaid;
            this.emi = emi;
            this.principalOutStanding = principalOutStanding;
            this.index = index;
            
        }
    }
        
    
    @AuraEnabled
    // Method that will be used for calcuating the Montlty Rate,emi
    public static List<Wrapper> getScheduleDoc(Decimal roi, Integer loanAmount,Integer tenure){
        System.debug('RateOfInterest'+roi);
        System.debug('loanAmount'+loanAmount);
        System.debug('tenure'+tenure);
        
        List<Wrapper> wrapList = new List<Wrapper>();
        
        if(roi!=null && loanAmount!=null && tenure!=null)
        {
           Decimal monthlyRate = roi/12/100;
           Integer tenureInMonths = tenure * 12;
           Double monthlyRateDouble = monthlyRate.doubleValue();
           Double emi = (loanAmount * monthlyRateDouble)/
               (1-Math.pow((1 + monthlyRateDouble), - tenureInMonths)); 
           Decimal emiAmount = emi;
           Decimal totalInterest = 0;
           Decimal principalOutStanding = loanAmount;
           Integer index = 1;
           for(Integer i=1; i<= tenureInMonths; i++)
           {
               Decimal interestPaid = principalOutStanding*monthlyRate;
               Decimal principalPaid = emiAmount - interestPaid;
               principalOutStanding-= principalPaid;  
               totalInterest += interestPaid; 
               
               System.debug('interestPaid'+interestPaid.setScale(2,RoundingMode.HALF_UP));
               System.debug('principalPaid'+principalPaid.setScale(2,RoundingMode.HALF_UP));
               System.debug('principalOutStanding'+principalOutStanding.setScale(2,RoundingMode.HALF_UP));
               System.debug('emiAmount'+emiAmount.setScale(2,RoundingMode.HALF_UP));
               System.debug('totalInterest'+totalInterest.setScale(2,RoundingMode.HALF_UP));
               
               Wrapper w = new Wrapper(interestPaid.setScale(2, RoundingMode.HALF_UP),
                                       principalPaid.setScale(2, RoundingMode.HALF_UP),
                                       emiAmount.setScale(2, RoundingMode.HALF_UP),
                                       principalOutStanding.setScale(2, RoundingMode.HALF_UP),
                                       index++);

               wrapList.add(w);
             }
            System.debug('WrapList++'+wrapList);
             return wrapList;
           }
        else
        { System.debug('incompete data inputs');
           return null;   
        }
         
        }
    }