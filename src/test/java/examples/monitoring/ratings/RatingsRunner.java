package examples.monitoring.ratings;

import com.intuit.karate.junit5.Karate;

public class RatingsRunner {
  @Karate.Test
  Karate testUsers() {
    return Karate.run("ratings").relativeTo(getClass());
  }
}
