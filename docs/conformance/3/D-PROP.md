- **D-PROP — what `>>PROPAGATE ON` propagates, and from where**. §2023:7.3.21.4 GR2 says "any exception
  condition raised and not handled … shall be propagated as though a GOBACK RAISING LAST statement were executed",
  while the two processing orders it feeds name the directive in exactly two places: §2023:14.6.13.1.3 GR6 for a FATAL
  condition with checking enabled (not EC-FLOW-GLOBAL-EXIT / -GOBACK), after 5)'s declarative, and §2023:14.6.13.1.5's
  EXIT/GOBACK item 3 for an exception OBJECT in the activating element. §2023:14.6.13.1.4, the order for a NONFATAL
  condition, has no propagation step — its 4) continues the statement. **(a) A nonfatal level-3 condition is not
  propagated**: the specific processing order governs, so an unhandled EC-OVERFLOW-STRING under PROPAGATE ON
  continues exactly as under OFF ("B CONTINUES") <!-- maintainers: `conformance:cases/7.3.21-PROPAGATE/w73d2_pb1119_propagate_on` -->. The texts of 2002, 2014 and 2023 agree in four places:
  - *The processing orders.* The order for a fatal condition has the propagation step (§2002:14.5.12.1.2 GR3, §2014:14.6.12.1.2 GR3, §2023:14.6.13.1.3 GR6); the order for a
    nonfatal one ends in "Execution of the statement continues as specified in the rules for that statement" (§2002:14.5.12.1.3 GR3, §2014:14.6.12.1.3 GR3,
    §2023:14.6.13.1.4 GR4).
  - *The RAISE statement*, whose rules name no PROPAGATE directive. §2002:14.8.28.3 GR3: "The effect of the RAISE statement is the same as that of a CONTINUE statement if one of the
    following is true:" a) "Exception-name-1 is specified, the exception condition is non-fatal, and there is no applicable declarative." §2014:14.9.28.3 GR1: "If there is no applicable
    declarative and the exception condition is nonfatal, processing continues with the statement following the RAISE statement." §2023:14.9.29.4 GR1 sends execution to
    the processing orders, and its NOTE says "For nonfatal exception conditions where there are no applicable exception processing procedures, the RAISE statement acts as a CONTINUE
    statement." A propagated condition would leave the element instead <!-- maintainers: `conformance:cases/7.3.21-PROPAGATE/propagate_on_nonfatal_raise` -->.
  - *The exclusion of EC-FLOW-GLOBAL-EXIT and EC-FLOW-GLOBAL-GOBACK.* The propagation step excepts these two, though the directive's own rule (§2002:7.2.17.3 GR2, §2014:7.3.18.3 GR2,
    §2023:7.3.21.4 GR2) speaks of any exception condition. So the step, and not the word "any", says which conditions are propagated.
  - *The annex on exception processing* (§2002:E.15, §2014:D.15, §2023:D.16.4) puts the directive under the fatal conditions alone: "If the exception condition is defined to be fatal, further
    processing depends on the PROPAGATE compiler directive." Of a nonfatal one it says "execution continues as specified in the rules for the statement".

  **(b) A MAIN program
  propagates nothing**: §2023:7.3.21.1 propagates "to the activating runtime element" and a run unit's main program has
  none — the literal GOBACK there is a STOP that ignores RAISING (§2023:14.9.18.4 GR3), which would end a failing run
  unit NORMALLY — so 7)'s abnormal termination stands <!-- maintainers: `conformance:AutomaticPropagationTests.MainProgram_HasNoActivator_Terminates` -->.
  **(c) An activator's re-propagated OBJECT is typed at run time**: "an applicable class or interface … specified in
  the RAISING phrase of the procedure division header in the activating element" is a test of the object itself against that header's
  classes (FACTORY OF: the factory object of the class) and interfaces; without a match EC-OO-EXCEPTION is propagated in its place <!-- maintainers: `conformance:AutomaticPropagationTests.ExceptionObject_ItemThree_ObjectOrEcOoException` -->; §2014:14.6.12.1.4
  states the same item. A fatal EC-I-O condition is propagated as the others are, since §2023:14.6.13.1.3 GR3 sends it on to
  6). The directive in effect at the first line of an element decides for the whole element. <!-- maintainers: Implemented at the one
  fatal default, `ConditionRaiseEmitter.Select`, and the EC-I-O arm of `__IoCheckEc`; ON/OFF is folded by the `>>PROPAGATE` timeline's
  `OnOffDirectiveState`. -->
