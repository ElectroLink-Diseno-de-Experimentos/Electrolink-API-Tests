package com.hampcoders.electrolink.assets.component;

import com.intuit.karate.junit5.Karate;

class TechnicianInventoryRunner {

    @Karate.Test
    Karate runComponentTests() {
        return Karate.run("Technician-Inventory-Management")
                .relativeTo(getClass());
    }
}