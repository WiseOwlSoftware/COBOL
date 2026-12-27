- **D-SECONDS-PAST-MIDNIGHT — every reference reads the clock.** This entry speaks for COBOL-2014 and COBOL-2023, the editions that have the function.
  Each reference to FUNCTION SECONDS-PAST-MIDNIGHT returns "the current local time of day provided by the system on which the
  function is evaluated" (`§2023:15.80.3 RV2`), so two references in one execution of a program may return different values.
  `§2023:15.4.1` says of numeric functions that "the returned value is the same for all instances of a given function within a
  single execution of the runtime element", and its list of exceptions, unchanged from COBOL-2002, which has no such function, does not name
  this one. The two sentences cannot both hold once time passes; the function's own rule is followed.
  <!-- maintainers: Witness: `conformance:cases/15.80.3-Returned-value-rules/seconds_past_midnight_advances`. -->
