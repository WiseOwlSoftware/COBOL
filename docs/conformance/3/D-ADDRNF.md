- **D-ADDRNF — a fatal address-resolution condition with checking OFF continues (§2023:14.6.13.1.3 GR8;
  §2023:8.4.3.13.4 GR4; §2023:8.4.3.12.4 GR4)**: `SET … TO ADDRESS OF PROGRAM` (and `SET … TO ENTRY`) that cannot locate the
  program sets EC-PROGRAM-NOT-FOUND and gives the address-identifier the predefined address NULL (§2023:8.4.3.13.4 GR4);
  `ADDRESS OF FUNCTION` likewise sets EC-FUNCTION-NOT-FOUND with NULL (§2023:8.4.3.12.4 GR4). A function address whose
  signature is not the receiving pointer's sets EC-FUNCTION-PTR-INVALID in the same statement, and there "no data items are
  changed" (§2023:14.9.39.4 GR14); so does a function-pointer sender that holds neither NULL nor such an address, in a SET, in
  INITIALIZE's implicit SET, and in the SET that fills a parameter's record from a BY CONTENT or BY VALUE argument. All three are FATAL in Table 13. With checking ENABLED the condition is handled as any other
  fatal condition is: the declarative runs, and a run that is not resumed terminates
  abnormally (§2023:14.6.13.1.3 5) / 7)). With checking NOT enabled, §2023:14.6.13.1.3 GR8 makes it the
  implementor's choice: "the implementor defines whether or not execution will continue, how it will continue, and
  how any receiving operands are affected". **Wise Owl COBOL continues with the next statement. For the two
  not-found conditions the receiving pointer holds NULL**, the value GR4 of each clause already assigns, so a program can test
  the pointer against NULL exactly as it would after a handled condition; **for EC-FUNCTION-PTR-INVALID it keeps its
  address**, and a parameter's record keeps the NULL it was allocated with. Rejected: terminating the run unit — GR4 and GR14 already define the receiving value, so continuing leaves a
  defined, testable result.
  **The signature is compared as the standard's prototypes are** (§2023:14.9.39.3 SR20): a registered function carries the
  identity of its signature, and a parameter, a returning item or a description that differs is another signature. The function
  that `ADDRESS OF FUNCTION identifier-1` names is known only when the statement runs, so the pair is decided there. As an
  argument by content or by value, a function of another signature does not conform (§2023:14.8.2.3.3), and the activation
  answers before any record is filled, whether or not the compiler knows the formal parameter: a CALL or a function
  reference is not successful, with EC-PROGRAM-ARG-MISMATCH, when both elements check that condition (§2023:14.9.4.4 GR3d,
  §2023:8.4.3.2.3 SR13), and an INVOKE locates no method, with EC-OO-METHOD (§2023:9.3.6, §2023:14.9.23.4 GR7b). When the two
  elements do not both check EC-PROGRAM-ARG-MISMATCH, the activation goes on to the SET that fills the parameter's record, and
  GR14 decides: EC-FUNCTION-PTR-INVALID, or, unchecked, a record that keeps its NULL.
  <!-- maintainers: Code sites: `ConditionRaiseEmitter.Select` (the one selection), `PtrEmitter.EmitSetEntry` and `PtrEmitter.EmitSetFunctionAddress` (the `_ = nf` lines),
  `PtrEmitter.ScreenedStores` and `ProgramAddresses.SentFunctionPointer`, `FunctionLanding.Land` and
  `ActivationMatch.RequireFunction`; pinned by
  `conformance-test:FatalRaiseSelectionTests` (the checking-off case) and
  `conformance:wiseowl/cases/A@2014-Rules/2014-DOC-A_1-63-unchecked-function`,
  `conformance:wiseowl/cases/14.9.39-SET/set_function_pointer_that_addresses_no_function`,
  `conformance:wiseowl/cases/14.9.4-CALL/located_function_of_another_signature_as_argument` and
  `conformance:wiseowl/cases/9.3.6-Method-invocation/invoke_with_a_located_function_address`. -->
