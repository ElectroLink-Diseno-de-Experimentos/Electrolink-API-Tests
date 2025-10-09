Feature: User Management - List and Retrieve Endpoints

  Background: Autenticación y Captura de Usuario
    * url 'http://localhost:8091'
    * def uniqueTime = new Date().getTime()
    * def clientUsername = 'user_test_' + uniqueTime
    * def clientPassword = 'Pass' + uniqueTime

    * def clientSignUpRequest = { username: '#(clientUsername)', password: '#(clientPassword)' }
    Given path '/api/v1/authentication/sign-up'
    And request clientSignUpRequest
    When method post
    Then status 201
    And match response contains { roles: '#array' }

    * def userRoles = response.roles

    * def signInRequest = { username: '#(clientUsername)', password: '#(clientPassword)' }
    Given path '/api/v1/authentication/sign-in'
    And request signInRequest
    When method post
    Then status 200
    And match response contains { token: '#string', id: '#number' }

    * def authToken = response.token
    * def currentUserId = response.id

  # ----------------------------------------------------------------------
  # PRUEBAS DE ÉXITO (Requieren Token Válido)
  # ----------------------------------------------------------------------

  Scenario: Get All Users (List Success 200)

    Given path '/api/v1/users'
    And header Authorization = 'Bearer ' + authToken
    When method get
    Then status 200
    And match response == '#array'
    And match response[*] contains { id: '#number', username: '#string', roles: '#array' }

  Scenario: Get Own Profile by ID (Success 200)

    Given path '/api/v1/users', currentUserId
      And header Authorization = 'Bearer ' + authToken
    When method get
    Then status 200
      And match response.id == currentUserId
      And match response.username == clientUsername
      And match response.roles == userRoles

  # ----------------------------------------------------------------------
  # PRUEBAS NEGATIVAS Y DE SEGURIDAD
  # ----------------------------------------------------------------------

  Scenario: Get All Users without Token (401 Unauthorized)

    Given path '/api/v1/users'
    When method get
    Then status 401

  Scenario: Get Non-Existent User ID (404 Not Found)

    * def nonExistentId = 999999999
    Given path '/api/v1/users', nonExistentId
    And header Authorization = 'Bearer ' + authToken
    When method get
    Then status 404

  Scenario: Get User by ID with Invalid Token (401 Unauthorized)

    * def invalidToken = 'malformed.token.signature'
    Given path '/api/v1/users', currentUserId
    And header Authorization = 'Bearer ' + invalidToken
    When method get
    Then status 401