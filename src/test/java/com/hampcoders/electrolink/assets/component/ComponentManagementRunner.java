package com.hampcoders.electrolink.assets.component;

import com.intuit.karate.junit5.Karate;

public class ComponentManagementRunner {
    @Karate.Test
    Karate runComponentTests() {
        return Karate.run("component-management.feature")
                .relativeTo(getClass());
    }
}
