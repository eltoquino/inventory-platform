package com.inventory.order.service;

import com.inventory.order.client.ProductClient;
import com.inventory.order.dto.CreateOrderRequest;
import com.inventory.order.dto.ProductDto;
import com.inventory.order.model.Order;
import com.inventory.order.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderRepository repository;
    private final ProductClient productClient;

    public List<Order> findAll() {
        return repository.findAll();
    }

    public Optional<Order> findById(Long id) {
        return repository.findById(id);
    }

    @Transactional
    public Order createOrder(CreateOrderRequest request) {
        // 1. Vérifier que le produit existe
        ProductDto product = productClient.getProduct(request.getProductId())
                .orElseThrow(() -> new IllegalArgumentException(
                        "Produit inconnu : " + request.getProductId()));

        // 2. Vérifier le stock disponible
        if (product.getStock() < request.getQuantity()) {
            throw new IllegalStateException("Stock insuffisant (disponible : "
                    + product.getStock() + ", demandé : " + request.getQuantity() + ")");
        }

        // 3. Décrémenter le stock côté product-service
        productClient.decrementStock(request.getProductId(), request.getQuantity());

        // 4. Créer la commande
        BigDecimal totalPrice = product.getPrice()
                .multiply(BigDecimal.valueOf(request.getQuantity()));

        Order order = Order.builder()
                .customerName(request.getCustomerName())
                .productId(product.getId())
                .productName(product.getName())
                .quantity(request.getQuantity())
                .unitPrice(product.getPrice())
                .totalPrice(totalPrice)
                .build();

        return repository.save(order);
    }

    @Transactional
    public boolean delete(Long id) {
        if (repository.existsById(id)) {
            repository.deleteById(id);
            return true;
        }
        return false;
    }
}
