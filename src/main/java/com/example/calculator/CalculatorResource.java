package com.example.calculator;

import jakarta.inject.Inject;
import jakarta.json.Json;
import jakarta.json.JsonObject;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.PathParam;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.QueryParam;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;

@Path("/calc")
@Produces(MediaType.APPLICATION_JSON)
public class CalculatorResource {
    @Inject
    private CalculatorService calculatorService;

    @GET
    @Path("/{operation}")
    public Response calculate(
            @PathParam("operation") String operation,
            @QueryParam("a") double a,
            @QueryParam("b") double b) {
        try {
            double result = switch (operation) {
                case "add" -> calculatorService.add(a, b);
                case "subtract" -> calculatorService.subtract(a, b);
                case "multiply" -> calculatorService.multiply(a, b);
                case "divide" -> calculatorService.divide(a, b);
                default -> throw new IllegalArgumentException("Unknown operation");
            };
            return Response.ok(resultObject(operation, a, b, result)).build();
        } catch (IllegalArgumentException exception) {
            JsonObject error = Json.createObjectBuilder()
                    .add("error", exception.getMessage())
                    .build();
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(error)
                    .build();
        }
    }

    private JsonObject resultObject(String operation, double a, double b, double result) {
        return Json.createObjectBuilder()
                .add("operation", operation)
                .add("a", a)
                .add("b", b)
                .add("result", result)
                .build();
    }
}
