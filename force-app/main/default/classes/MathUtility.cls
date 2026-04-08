/*
 ******************************************************
 * @Name of the Class: MathUtility.cls
 * @description      : Performing Calculation Operation 
 * @Author           : Arun Kumar
 * @Created Date     : 04-02-2025
 ******************************************************
 */
public class MathUtility{

    public static Decimal add(Decimal a, Decimal b) {
        Decimal c = a + b;
        System.debug('Addition'+c);
        return c;
        
    }

    public static Decimal subtract(Decimal a, Decimal b) {
        return a - b;
    }
    

    public static Decimal multiply(Decimal a, Decimal b) {
        return a * b;
    }
    

    public static Decimal divide(Decimal a, Decimal b) {
        if (b == 0) {
            throw new MathException('Division by zero is not allowed');
        }
        return a / b;
    }
    

    public static Decimal modulus(Decimal a, Decimal b) {
        if (b == 0) {
            throw new MathException('Modulus by zero is not allowed');
        }
        return Math.mod(a.longValue(), b.longValue());
    }
    
    // Custom exception class for math operations
    public class MathException extends Exception {

    }
}