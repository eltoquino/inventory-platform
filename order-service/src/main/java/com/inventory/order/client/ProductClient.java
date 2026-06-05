package com.inventory.order.client;

import com.inventory.order.dto.ProductDto;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatusCode;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.client.WebClient;
import org.springframework.web.reactive.function.client.WebClientResponseException;

import java.time.Duration;
import java.util.Optional;


@Component
@Slf4j
public class ProductClient {

    private final WebClient webClient;

    public ProductClient(WebClient.Builder builder,
                         @Value("${product-service.url:http://localhost:8080}") String baseUrl) {
        this.webClient = builder.baseUrl(baseUrl).build();
        log.info("ProductClient initialisé sur {}", baseUrl);
    }

    public Optional<ProductDto> getProduct(Long id) {
        try {
            ProductDto product = webClient.get()
                    .uri("/api/products/{id}", id)
                    .retrieve()
                    .onStatus(HttpStatusCode::is4xxClientError, response ->
                            response.bodyToMono(String.class).map(body ->
                                    new RuntimeException("Produit non trouvé: " + body)))
                    .bodyToMono(ProductDto.class)
                    .timeout(Duration.ofSeconds(5))
                    .block();
            return Optional.ofNullable(product);
        } catch (WebClientResponseException.NotFound e) {
            return Optional.empty();
        } catch (Exception e) {
            log.error("Erreur appel product-service pour id={} : {}", id, e.getMessage());
            throw new RuntimeException("product-service indisponible", e);
        }
    }

    public Optional<ProductDto> decrementStock(Long id, int quantity) {
        try {
            ProductDto product = webClient.post()
                    .uri(uriBuilder -> uriBuilder
                            .path("/api/products/{id}/decrement-stock")
                            .queryParam("quantity", quantity)
                            .build(id))
                    .retrieve()
                    .bodyToMono(ProductDto.class)
                    .timeout(Duration.ofSeconds(5))
                    .block();
            return Optional.ofNullable(product);
        } catch (WebClientResponseException.NotFound e) {
            return Optional.empty();
        } catch (WebClientResponseException.Conflict e) {
            throw new IllegalStateException("Stock insuffisant côté product-service");
        }
    }
}
