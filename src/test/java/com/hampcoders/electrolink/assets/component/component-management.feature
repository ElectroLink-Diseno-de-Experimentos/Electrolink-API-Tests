Feature: Component Management (using a technician account)

  Background:
    * url 'http://localhost:8091/api/v1'
    * def randomValue = function(){ return java.lang.Math.floor(java.lang.Math.random() * 9999999999999) }
    * def username = 'tech_user_' + randomValue()
    * def password = 'StrongPass123!'

    # ️Crear usuario técnico
    Given path 'authentication/sign-up'
    And request
    """
    {
      "username": "#(username)",
      "password": "#(password)",
      "roles": ["ROLE_TECHNICIAN"]
    }
    """
    When method post
    Then status 201
    * def technicianId = response.id
    * print 'Técnico creado con ID:', technicianId

    # 2️Iniciar sesión con el técnico
    Given path 'authentication/sign-in'
    And request
    """
    {
      "username": "#(username)",
      "password": "#(password)"
    }
    """
    When method post
    Then status 200
    * def token = response.token
    * print 'Sesión iniciada con token:', token

  # ----------------------------------------------------------------------
  # US-31 E1: Crear componente eléctrico
  # ----------------------------------------------------------------------
  Scenario: Crear un nuevo componente
    Given path 'components'
    And header Authorization = 'Bearer ' + token
    And request
    """
    {
      "name": #( 'Condensador_' + randomValue() ),
      "description": "Componente de prueba - creación",
      "componentTypeId": 1,
      "isActive": true
    }
    """
    When method post
    Then status 201
    * def componentId = response.id
    * print 'Componente creado con ID:', componentId


  # ----------------------------------------------------------------------
  # US-32 E1: Actualizar un componente eléctrico existente
  # ----------------------------------------------------------------------
  Scenario: Actualizar un componente existente
    # Crear componente base
    Given path 'components'
    And header Authorization = 'Bearer ' + token
    And request
    """
    {
      "name": "Resistor_#(randomValue())",
      "description": "Componente base para pruebas",
      "componentTypeId": 1,
      "isActive": true
    }
    """
    When method post
    Then status 201
    * def componentId = response.id
    * print 'Componente base creado con ID:', componentId

    # Actualizar componente
    Given path 'components', componentId
    And header Authorization = 'Bearer ' + token
    And request
    """
    {
      "name": "Resistor_Modificado",
      "description": "Componente actualizado",
      "componentTypeId": 1,
      "isActive": true
    }
    """
    When method put
    Then status 200
    And match response.name == 'Resistor_Modificado'

  # ----------------------------------------------------------------------
  # US-33 E1: Eliminar un componente eléctrico existente
  # ----------------------------------------------------------------------
  Scenario: Eliminar un componente existente
    # Crear componente base
    Given path 'components'
    And header Authorization = 'Bearer ' + token
    And request
    """
    {
      "name": "Capacitor_#(randomValue())",
      "description": "Componente a eliminar",
      "componentTypeId": 1,
      "isActive": true
    }
    """
    When method post
    Then status 201
    * def componentId = response.id
    * print 'Componente base creado con ID:', componentId

    # Eliminar componente
    Given path 'components', componentId
    And header Authorization = 'Bearer ' + token
    When method delete
    Then status 204
