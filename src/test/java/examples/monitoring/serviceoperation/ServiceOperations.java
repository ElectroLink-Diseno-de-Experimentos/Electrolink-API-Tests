package examples.monitoring.serviceoperation;

import com.intuit.karate.junit5.Karate;

public class ServiceOperations {
  @Karate.Test
  Karate testUsers() {
    return Karate.run("service-operations").relativeTo(getClass());
  }
}
