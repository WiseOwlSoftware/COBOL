- **D-NONFATAL-UNCHECKED — a nonfatal exception condition whose checking is not enabled changes nothing.** "If checking is not
  enabled, execution continues as if the exception did not occur unless there are one or more specific rules about special
  action to be taken for the conditions that caused the exception" (§2023:14.6.13.1.4). Two other places say that the results
  are undefined, or the implementor's to define (§2023:7.3.25.4 GR6; NOTE 3 of §2023:14.6.13.1.1). COBOL-2002 and COBOL-2014
  have only the first statement (§2002:14.5.12.1.3, §2014:14.6.12.1.3). Wise Owl COBOL follows it in the three editions. The
  statement does what its own rules say, its ON phrase included, the next statement is executed, no declarative for the
  exception-name runs, and `FUNCTION EXCEPTION-STATUS` does not change. A STRING that overflows, for example, has filled its
  receiving item. A program that never mentions exceptions behaves as it did before the language had them. The compiler warns
  of a RAISE statement for a condition that is not enabled (COBOL3803). Fatal conditions are at D-FATAL-UNCHECKED.
  <!--maintainers: Pinned by `conformance:wiseowl/cases/14.6.13.1.4-Nonfatal-exception-conditions/nonfatal_unchecked_goes_on`
  and   `conformance:cases/14.6.13.1.4-Nonfatal-exception-conditions/free_of_unallocated_storage_unchecked`. -->
