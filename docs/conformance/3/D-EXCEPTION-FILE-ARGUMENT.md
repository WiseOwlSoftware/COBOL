- **D-EXCEPTION-FILE-ARGUMENT — EXCEPTION-FILE with a file-name returns the I-O status the file connector has now (§2023:15.28.4 RV2).**
  This entry speaks for COBOL-2023, the edition that has the argument. `§2023:15.28.1` describes the value as the one "associated with the
  last exception status for that file-name", so after an at end condition and a successful CLOSE it could still be 10. But
  `§2023:14.6.13.1.1` defines one last exception status for the whole run unit and none for a file, and the returned value rule says "The first two
  characters are the I-O status value in alphanumeric characters", with spaces only for a file connector that was never used.
  **Determination:** the function returns the current I-O status value and the file-name, so 00 after a later successful statement. Without an argument it
  still describes the last exception status. <!-- maintainers: Code: `CobolFile.ExceptionFile`. Witnesses:
  `conformance:cases/15.28.4-Returned-value-rules/exception_file_arg` and
  `conformance:wiseowl/cases/15.28.4-Returned-value-rules/pb9204_exception_file_after_a_successful_statement`. -->
