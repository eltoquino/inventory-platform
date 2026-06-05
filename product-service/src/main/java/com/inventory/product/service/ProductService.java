package com.inventory.product.service;

import com.inventory.product.model.Product;
import com.inventory.product.repository.ProductRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class ProductService {

    private final ProductRepository repository;

    public List<Product> findAll() {
        return repository.findAll();
    }

    public Optional<Product> findById(Long id) {
        return repository.findById(id);
    }

    @Transactional
    public Product create(Product product) {
        product.setId(null);
        return repository.save(product);
    }

    @Transactional
    public Optional<Product> update(Long id, Product update) {
        return repository.findById(id).map(existing -> {
            existing.setName(update.getName());
            existing.setDescription(update.getDescription());
            existing.setPrice(update.getPrice());
            existing.setStock(update.getStock());
            return repository.save(existing);
        });
    }

    @Transactional
    public boolean delete(Long id) {
        if (repository.existsById(id)) {
            repository.deleteById(id);
            return true;
        }
        return false;
    }

    @Transactional
    public Optional<Product> decrementStock(Long id, int quantity) {
        return repository.findById(id).map(product -> {
            if (product.getStock() < quantity) {
                throw new IllegalStateException("Stock insuffisant pour le produit " + id);
            }
            product.setStock(product.getStock() - quantity);
            return repository.save(product);
        });
    }
}
