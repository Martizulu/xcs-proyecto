package com.example.calculator;

import jakarta.enterprise.context.RequestScoped;
import jakarta.inject.Inject;
import jakarta.inject.Named;

@Named
@RequestScoped
public class CalculatorBean {
    @Inject
    private CalculatorService calculatorService;

    private double a;
    private double b;
    private Double result;
    private String errorMessage;

    public void add() {
        calculate(() -> calculatorService.add(a, b));
    }

    public void subtract() {
        calculate(() -> calculatorService.subtract(a, b));
    }

    public void multiply() {
        calculate(() -> calculatorService.multiply(a, b));
    }

    public void divide() {
        calculate(() -> calculatorService.divide(a, b));
    }

    private void calculate(Operation operation) {
        errorMessage = null;
        try {
            result = operation.execute();
        } catch (IllegalArgumentException exception) {
            result = null;
            errorMessage = exception.getMessage();
        }
    }

    public double getA() {
        return a;
    }

    public void setA(double a) {
        this.a = a;
    }

    public double getB() {
        return b;
    }

    public void setB(double b) {
        this.b = b;
    }

    public Double getResult() {
        return result;
    }

    public String getErrorMessage() {
        return errorMessage;
    }

    @FunctionalInterface
    private interface Operation {
        double execute();
    }
}
