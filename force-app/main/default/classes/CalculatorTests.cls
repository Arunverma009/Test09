@isTest
private with sharing class CalculatorTests {
   @isTest
   static void testDivideByZero(){
    // Arrange
    Integer numerator = 10;
    Integer denominator = 0;
    try
    {
        Calculator.divide(numerator,denominator);
        System.assert(false,'Exception should be thrown');
    }catch(Calculator.CalculatorException e)
    {
        System.assertEquals('You still can\'t divide by zero',e.getMessage());
    }
    
   }
}