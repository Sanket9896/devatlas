package com.devatlas.common.config;

import io.swagger.v3.oas.models.ExternalDocumentation;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Contact;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.info.License;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Describes the API as a whole for the generated OpenAPI document.
 *
 * <p>Per-endpoint documentation belongs on the controllers themselves, next to the
 * code it describes — documentation that lives far from its subject goes stale.
 * This class only carries information that has no single owning endpoint.
 *
 * <p>The version is read from {@code info.app.version}, which Maven resource
 * filtering populates from the project version at build time. The published spec
 * therefore cannot drift from the artifact that serves it.
 */
@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI devAtlasOpenApi(@Value("${info.app.version:unknown}") String applicationVersion) {
        return new OpenAPI()
                .info(new Info()
                        .title("DevAtlas API")
                        .version(applicationVersion)
                        .description("""
                                Backend API for DevAtlas — an interactive software engineering \
                                learning platform.

                                This API owns the **catalog** (modules and lessons), **quizzes** \
                                (including answer keys, which are never exposed before submission) \
                                and **learner progress**.

                                Lesson content itself is deliberately not served here: prose and \
                                interactive visualizations live in the frontend as Markdown and Vue \
                                components. A lesson's `contentKey` is the pointer that joins the two.""")
                        .contact(new Contact()
                                .name("DevAtlas")
                                .url("https://github.com/Sanket9896/DevAtlas"))
                        .license(new License()
                                .name("MIT")
                                .url("https://opensource.org/licenses/MIT")))
                .externalDocs(new ExternalDocumentation()
                        .description("Project README")
                        .url("https://github.com/Sanket9896/DevAtlas#readme"));
    }
}
