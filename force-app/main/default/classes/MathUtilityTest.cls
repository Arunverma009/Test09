/*
 ******************************************************
 * @Name of the Class: MathUtilityTest.cls
 * @description      : Performing Calculation Operation Test Class
 * @Author           : Arun Kumar
 * @Created Date     : 04-02-2025
 ******************************************************
 */
@IsTest
private class MathUtilityTest {
    
    @IsTest
    static void testAddition() {
        // Test positive numbers
        Decimal result1 = MathUtility.add(5, 3);
        System.assertEquals(8, result1, 'Addition of 5 and 3 should be 8');
        
        // Test negative numbers
        Decimal result2 = MathUtility.add(-5, -3);
        System.assertEquals(-8, result2, 'Addition of -5 and -3 should be -8');
        
        // Test decimal numbers
        Decimal result3 = MathUtility.add(2.5, 3.5);
        System.assertEquals(6.0, result3, 'Addition of 2.5 and 3.5 should be 6.0');
    }
    
    @IsTest
    static void testSubtraction() {
        // Test positive numbers
        Decimal result1 = MathUtility.subtract(5, 3);
        System.assertEquals(2, result1, 'Subtraction of 3 from 5 should be 2');
        
        // Test negative numbers
        Decimal result2 = MathUtility.subtract(-5, -3);
        System.assertEquals(-2, result2, 'Subtraction of -3 from -5 should be -2');
        
        // Test decimal numbers
        Decimal result3 = MathUtility.subtract(5.5, 2.5);
        System.assertEquals(3.0, result3, 'Subtraction of 2.5 from 5.5 should be 3.0');
    }
    
    @IsTest
    static void testMultiplication() {
        // Test positive numbers
        Decimal result1 = MathUtility.multiply(5, 3);
        System.assertEquals(15, result1, 'Multiplication of 5 and 3 should be 15');
        
        // Test negative numbers
        Decimal result2 = MathUtility.multiply(-5, 3);
        System.assertEquals(-15, result2, 'Multiplication of -5 and 3 should be -15');
        
        // Test decimal numbers
        Decimal result3 = MathUtility.multiply(2.5, 2);
        System.assertEquals(5.0, result3, 'Multiplication of 2.5 and 2 should be 5.0');
    }
    
    @IsTest
    static void testDivision() {
        // Test normal division
        Decimal result1 = MathUtility.divide(6, 2);
        System.assertEquals(3, result1, 'Division of 6 by 2 should be 3');
        
        // Test decimal division
        Decimal result2 = MathUtility.divide(5, 2);
        System.assertEquals(2.5, result2, 'Division of 5 by 2 should be 2.5');
        
        // Test division by zero
        try {
            Decimal result3 = MathUtility.divide(5, 0);
            System.assert(false, 'Division by zero should throw an exception');
        } catch (MathUtility.MathException e) {
            System.assertEquals('Division by zero is not allowed', e.getMessage(), 
                             'Incorrect exception message for division by zero');
        }
    }
    
    @IsTest
    static void testModulus() {
        // Test normal modulus
        Decimal result1 = MathUtility.modulus(7, 3);
        System.assertEquals(1, result1, 'Modulus of 7 divided by 3 should be 1');
        
        // Test zero modulus
        Decimal result2 = MathUtility.modulus(6, 3);
        System.assertEquals(0, result2, 'Modulus of 6 divided by 3 should be 0');
        
        // Test modulus by zero
        try {
            Decimal result3 = MathUtility.modulus(5, 0);
            System.assert(false, 'Modulus by zero should throw an exception');
        } catch (MathUtility.MathException e) {
            System.assertEquals('Modulus by zero is not allowed', e.getMessage(), 
                             'Incorrect exception message for modulus by zero');
        }
    }
}