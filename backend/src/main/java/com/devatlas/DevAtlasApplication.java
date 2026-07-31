package com.devatlas;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Entry point for the DevAtlas API.
 *
 * <p>This class sits in the root package on purpose: {@code @SpringBootApplication}
 * implies {@code @ComponentScan} rooted here, so every feature package below
 * {@code com.devatlas} is discovered without additional configuration.
 */
@SpringBootApplication
public class DevAtlasApplication {

    public static void main(String[] args) {
        SpringApplication.run(DevAtlasApplication.class, args);
    }
}
