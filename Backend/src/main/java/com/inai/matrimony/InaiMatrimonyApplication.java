package com.inai.matrimony;

import com.inai.matrimony.config.AppProperties;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;

@SpringBootApplication
@EnableConfigurationProperties(AppProperties.class)
public class InaiMatrimonyApplication {
    public static void main(String[] args) {
        SpringApplication.run(InaiMatrimonyApplication.class, args);
    }
}
