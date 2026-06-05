package com.inventory.order.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class CreateOrderRequest {

    @NotBlank
    private String customerName;

    @NotNull
    private Long productId;

    @NotNull
    @Min(1)
    private Integer quantity;
}
