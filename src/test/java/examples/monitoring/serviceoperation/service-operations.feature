Feature: Service-Operations - CRUD Functions

  Background: Authentication and capture of the user
    * url 'http://localhost:8091'
    * def auth = callonce read('../authentication-setup.feature')

    * def authToken = auth.response.authToken
    * def currentTechnicianId = auth.response.currentTechnicianId

  # ----------------------------------------------------------------------
  # PRUEBAS DE ÉXITO (Requieren Token Válido)
  # ----------------------------------------------------------------------

  Scenario: Service Operation Full Lifecycle (Create, Get, Update Status)
    # --------------------------------------------------
    # 1. POST Service Operation (Create)
    # --------------------------------------------------
    * def expectedRequestId = 1004
    * def createServiceOperationRequest =
      """
      {
        "requestId": '#(expectedRequestId)',
        "technicianId": '#(currentTechnicianId)'
      }
      """
      Given path '/api/v1/service-operations'
        And header Authorization = 'Bearer ' + authToken
        And request createServiceOperationRequest
      When method post
      Then status 201
        And match response contains
        """
        {
          "id": "#number",
          "requestId": '#(expectedRequestId)',
          "technicianId": '#(currentTechnicianId)'
        }
        """
    * def createdId = response.id
    * def createdRequestId = response.requestId

  # --------------------------------------------------
  # 2. GET Service Operation by ID (Read)
  # --------------------------------------------------
    Given path '/api/v1/service-operations', createdId
    And header Authorization = 'Bearer ' + authToken
    When method get
    Then status 200
    And match response ==
      """
      {
        "id": "#(createdId)",
        "requestId": "#(createdRequestId)",
        "technicianId": "#(currentTechnicianId)",
        "startedAt": "#string",
        "completedAt": "#null",
        "currentStatus": "IN_PROGRESS"
      }
      """

  # --------------------------------------------------
  # 3. PUT Update Service Status to COMPLETED (Update)
  # --------------------------------------------------
    * def updateStatusRequest =
      """
      {
        "serviceOperationId": '#(createdId)',
        "newStatus": "COMPLETED"
      }
      """
    Given path '/api/v1/service-operations/status'
    And header Authorization = 'Bearer ' + authToken
    And request updateStatusRequest
    When method put
    Then status 204

  # --------------------------------------------------
  # 4. GET Read Service Operations by technicianId (Update)
  # --------------------------------------------------
    Given path '/api/v1/service-operations/technicians', currentTechnicianId
    And header Authorization = 'Bearer ' + authToken
    When method get
    Then status 200
    And match each response contains { technicianId: '#(currentTechnicianId)', currentStatus: '#string' }