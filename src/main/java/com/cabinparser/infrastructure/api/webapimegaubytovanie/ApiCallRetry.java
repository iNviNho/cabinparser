package com.cabinparser.infrastructure.api.webapimegaubytovanie;

import io.micronaut.http.client.exceptions.ResponseClosedException;
import java.io.IOException;
import java.net.SocketException;
import java.time.Duration;
import java.util.function.Supplier;
import lombok.extern.slf4j.Slf4j;

@Slf4j
public final class ApiCallRetry {

  private static final int MAX_ATTEMPTS = 4;
  private static final Duration INITIAL_DELAY = Duration.ofMillis(500);

  private ApiCallRetry() { }

  public static <T> T execute(final String operation, final Supplier<T> request) {
    for (int attempt = 1; ; attempt++) {
      try {
        return request.get();
      } catch (final RuntimeException exception) {
        if (!isConnectionFailure(exception) || attempt >= MAX_ATTEMPTS) {
          throw exception;
        }

        final long delayMillis = INITIAL_DELAY.toMillis() * (1L << (attempt - 1));
        log.warn("{} failed due to a connection error; retrying attempt {}/{} in {} ms",
          operation, attempt + 1, MAX_ATTEMPTS, delayMillis, exception);
        try {
          Thread.sleep(delayMillis);
        } catch (final InterruptedException interruptedException) {
          Thread.currentThread().interrupt();
          throw new IllegalStateException("Interrupted while retrying " + operation, interruptedException);
        }
      }
    }
  }

  private static boolean isConnectionFailure(final Throwable exception) {
    for (Throwable cause = exception; cause != null; cause = cause.getCause()) {
      if (cause instanceof ResponseClosedException || cause instanceof IOException ||
        cause instanceof SocketException) {
        return true;
      }
    }
    return false;
  }
}
