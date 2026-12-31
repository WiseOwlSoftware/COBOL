- **D-MCS-WAIT — CONTINUE AFTER of a RECEIVE**. §2023:14.9.31.4 GR2 completes the RECEIVE "when the message or an exception is returned from the
  MCS or when the CONTINUE parameters are completed", content of identifier-1 then all spaces and the RECEIVE successful, and gives MESSAGE RECEIVED no other meaning. `CONTINUE AFTER MESSAGE RECEIVED` polls: a waiting
  message is received, otherwise identifier-1 is spaces, data-name-2 zero and the statement successful. The message tag then keeps the NULL it had:
  §2023:14.9.31.4 GR1 a) gives a successful RECEIVE the tag of the requestor, and there is none. A program that polls tests the tag, or the length, to learn whether a
  message came, and does not use the tag in a SEND. `CONTINUE AFTER arithmetic-expression-1 SECONDS` waits at most that long, the interval evaluated by the rule of
  the CONTINUE statement (whole milliseconds, at most 86,400 seconds, A.1 item 39 in §7; §2023:14.9.9.4 GR1 "the implementor shall specify the maximum meaningful value"); <!-- maintainers: `CobolTiming.IntervalMilliseconds`, `CobolTiming.MaxSeconds`. --> a negative value is zero, a poll,
  and EC-CONTINUE-LESS-THAN-ZERO is set to exist when its checking is enabled, nonfatal, the RECEIVE successful. The deadline runs on the host's time source, never the run unit's `Clock`, which `WISEOWL_COBOL_CLOCK` may freeze. A SEND has no time limit.
  <!-- maintainers: The tag and the length after the time limit are pinned by `conformance:wiseowl/cases/14.9.31-RECEIVE/receive_time_limit_keeps_the_tag`. -->
