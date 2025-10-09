Feature: User Authentication - Sign In

  Background: Configuración Base y Pre-requisitos
    * url 'http://localhost:8091'

    * def uniqueTime = new Date().getTime()
    * def uniqueUsername = 'test_user_' + uniqueTime
    * def uniquePassword = 'TestPassword123'

    Given path '/api/v1/authentication', 'sign-up'
    And request { username: '#(uniqueUsername)', password: '#(uniquePassword)' }
    When method post
    Then status 201

    * def createdUserId = response.id
    * print 'Usuario creado con ID:', createdUserId

  # --- Escenario de Éxito: Uso de Credenciales Válidas ---

  Scenario: User Sign In with Valid Credentials (Éxito)
    * def signInRequest =
      """
      {
        "username": "#(uniqueUsername)",
        "password": "#(uniquePassword)"
      }
      """
    Given path '/api/v1/authentication', 'sign-in'
    And request signInRequest
    When method post
    Then status 200
    And match response contains { id: '#(createdUserId)', username: '#(uniqueUsername)', token: '#string' }
    And match $.token != null

  # --- Escenario de Fallo: Contraseña Incorrecta ---

  Scenario: User Sign In with Incorrect Password (Fallo de Hashing)
    * def signInRequest =
      """
      {
        "username": "#(uniqueUsername)",
        "password": "ContraseñaIncorrecta"
      }
      """
    Given path '/api/v1/authentication', 'sign-in'
    And request signInRequest
    When method post
    Then status 401

  # --- Escenario de Fallo: Usuario No Existente ---

  Scenario: User Sign In with Non-Existing Username (Fallo de Búsqueda)
    * def nonExistingUserRequest =
      """
      {
        "username": "usuarioQueNoExiste_404_test",
        "password": "cualquierContraseña"
      }
      """
    Given path '/api/v1/authentication', 'sign-in'
    And request nonExistingUserRequest
    When method post
    Then status 401

  # --- Escenario de Fallo: Input Malformado ---

  Scenario: User Sign In with Missing Credentials (Fallo de Input)
    * def missingUsernameRequest =
      """
      {
        "password": "#(uniquePassword)"
      }
      """
    Given path '/api/v1/authentication', 'sign-in'
    And request missingUsernameRequest
    When method post
    Then status 401
