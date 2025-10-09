Feature: Authentication Setup

  Background: Setup Unique Credentials
    * url 'http://localhost:8091'
    * def uniqueTime = new Date().getTime()
    * def technicianUsername = 'tech_one_time_' + uniqueTime
    * def technicianPassword = 'TechPassword_' + uniqueTime

  # Usamos variables únicas para el registro inicial.

  Scenario: Register and Sign In Technician
    * def technicianSignUpRequest =
      """
      {
        "username": '#(technicianUsername)',
        "password": '#(technicianPassword)',
        "roles": [
          "ROLE_TECHNICIAN"
        ]
      }
      """
    Given path '/api/v1/authentication/sign-up'
    And request technicianSignUpRequest
    When method post
    Then status 201

    * def signInRequest = { username: '#(technicianUsername)', password: '#(technicianPassword)' }
    Given path '/api/v1/authentication/sign-in'
    And request signInRequest
    When method post
    Then status 200
    And match response contains { id: '#number', token: '#string', }

    * def response = { currentTechnicianId: '#(response.id)', authToken: '#(response.token)' }