package com.example.calculator;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import org.junit.jupiter.api.Test;

class CalculatorServiceTest {
    private final CalculatorService calculatorService = new CalculatorService();

    @Test
    void addsNumbers() {
        assertEquals(8.0, calculatorService.add(5.0, 3.0));
    }

    @Test
    void subtractsNumbers() {
        assertEquals(2.0, calculatorService.subtract(5.0, 3.0));
    }

    @Test
    void multipliesNumbers() {
        assertEquals(15.0, calculatorService.multiply(5.0, 3.0));
    }

    @Test
    void dividesNumbers() {
        assertEquals(2.5, calculatorService.divide(5.0, 2.0));
    }

    @Test
    void rejectsDivisionByZero() {
        assertThrows(IllegalArgumentException.class, () -> calculatorService.divide(5.0, 0.0));
    }
}
