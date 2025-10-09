Feature: User Authentication - Sign Up

  Background:
    * url 'http://localhost:8091'

  Scenario: User Sign Up with Specific Roles (Éxito)
    * def signUpRequest =
      """
      {
        "username": "dosRoles",
        "password": "dosRoles",
        "roles": [
          "ROLE_HOMEOWNER", "ROLE_CLIENT"
        ]
      }
      """
    Given path '/api/v1/authentication', 'sign-up'
    And request signUpRequest
    When method post
    Then status 201
    And match response contains { id: '#number', username: 'dosRoles', roles: '#array' }
    And match response.roles contains only ['ROLE_HOMEOWNER', 'ROLE_CLIENT']

  Scenario: User Sign Up with Default Role (Éxito sin especificar roles)
    * def signUpRequestWithRole =
      """
      {
        "username": "cliente@electrolink.com",
        "password": "clienteContraseña"
      }
      """
    Given path '/api/v1/authentication', 'sign-up'
    And request signUpRequestWithRole
    When method post
    Then status 201
    And match response contains { id: '#number', username: 'cliente@electrolink.com', roles: ['ROLE_CLIENT'] }

  Scenario: User Sign Up with Existing Username (Fallo de Negocio)
    * def existingUserRequest =
      """
      {
        "username": "roleDefault",
        "password": "roleDefault"
      }
      """
    Given path '/api/v1/authentication', 'sign-up'
    And request { username: 'roleDefault', password: 'initialPassword' }
    When method post
    Then status 201

    Given path '/api/v1/authentication', 'sign-up'
    And request existingUserRequest
    When method post
    Then status 401

  Scenario: User Sign Up with Non-Existing Role (Fallo de Negocio)
    * def invalidRoleRequest =
      """
      {
        "username": "adminInvalido",
        "password": "pass",
        "roles": ["ROLE_SUPER_ADMIN_QUE_NO_EXISTE"]
      }
      """
    Given path '/api/v1/authentication', 'sign-up'
    And request invalidRoleRequest
    When method post
    Then status 401

  Scenario: User Sign Up with Invalid Input (Fallo de Validación)
    * def invalidInputRequest =
      """
      {
        "username": "",
        "password": "a"
      }
      """
    Given path '/api/v1/authentication', 'sign-up'
    And request invalidInputRequest
    When method post
    Then status 401