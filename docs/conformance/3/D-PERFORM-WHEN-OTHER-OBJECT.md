- **D-PERFORM-WHEN-OTHER-OBJECT — Exception-checking PERFORM — an exception object raised in imperative-statement-1
  (§2023:14.9.28.4 GR18, GR14; §2023:14.6.13.1.5)**. The WHEN phrases of Format 3 name exception-names, and §2023:14.6.13.1.5,
  which says what a raised exception object does, names only the USE statement. §2023:14.6.13.1.1 says that an exception condition
  "is either a condition associated with a specific exception status indicator or an exception object", and GR18 gives WHEN OTHER
  "any exception condition that is not associated with any exception condition specified in a WHEN phrase". **An exception object
  is taken by WHEN OTHER.** That holds for an object a RAISE statement in imperative-statement-1 raises and for one a program,
  function or method activated there returns with GOBACK RAISING or EXIT RAISING. EXCEPTION-OBJECT references the object while
  imperative-statement-3 runs, WHEN COMMON follows, and no USE declarative runs (GR18). Execution then continues after the
  statement that raised or returned the object, as after a nonfatal condition (GR20). GR14 limits WHEN OTHER to the conditions
  that are enabled, and an exception object always is (§2023:7.3.25.3 SR2, NOTE). A WHEN phrase that names an exception-name,
  EC-ALL included, does not take an object, because no exception-name is associated with one. In a PERFORM without WHEN OTHER the
  object goes to the next PERFORM around it that has the phrase, and then to the USE statements.
  <!-- maintainers: `PerformFrameStack.RunTopFrame` with no exception-name, asked by `ConditionRaiseEmitter.SelectObject` for the
  RAISE statement and for the pickup after an activation. -->
