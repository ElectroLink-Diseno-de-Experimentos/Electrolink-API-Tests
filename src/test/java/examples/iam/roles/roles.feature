Feature: Role Management - Administration & Security Tests

  Background: Autenticación de Usuario de Bajo Privilegio (CLIENT)
    * url 'http://localhost:8091/api/v1'
    * def uniqueTime = new Date().getTime()
    * def clientUsername = 'client_test_' + uniqueTime
    * def clientPassword = 'ClientPass' + uniqueTime

    * def clientSignUpRequest =
      """
      {
        "username": "#(clientUsername)",
        "password": "#(clientPassword)",
        "roles": ["ROLE_CLIENT"]
      }
      """
    Given path '/authentication/sign-up'
    And request clientSignUpRequest
    When method post
    Then status 201
    * print 'Usuario de bajo privilegio creado:', clientUsername

    * def signInRequest =
      """
      {
        "username": "#(clientUsername)",
        "password": "#(clientPassword)"
      }
      """
    Given path '/authentication/sign-in'
    And request signInRequest
    When method post
    Then status 200
    And match response contains { token: '#string' }
    * def authToken = response.token

  Scenario: Get All Roles with Valid Token (Success 200)

    Given path '/roles'
    And header Authorization = 'Bearer ' + authToken
    When method get
    Then status 200
    And match response == '#array'
    And match response[*] contains { id: '#number', name: '#string' }
    And match response contains deep
      """
      [
        { "name": "ROLE_HOMEOWNER" },
        { "name": "ROLE_TECHNICIAN" },
        { "name": "ROLE_CLIENT" }
      ]
      """

  Scenario: Access Roles without Authentication (Expected 401 Unauthorized)

    Given path '/roles'
    When method get
    Then status 401

  Scenario: Access Roles with Invalid/Malformed Token (Expected 401 Unauthorized)

    * def invalidToken = 'fake.token.malformed'
    Given path '/roles'
      And header Authorization = 'Bearer ' + invalidToken
    When method get
    Then status 401
