- **D-EXIT-PERFORM-NESTED — EXIT PERFORM in an inline PERFORM that stands in an exception-checking PERFORM (§2023:14.9.14.3 SR8,
  §2023:14.9.14.4 GR4 and GR5)**: §2023:14.9.14.3 SR8 forbids CYCLE "within an exception-checking PERFORM statement", and GR4 speaks of an EXIT PERFORM "specified in
  an exception-checking PERFORM statement". Read of every enclosing statement, the two would refuse `EXIT PERFORM CYCLE` in a loop only because a
  handler surrounds the loop, and would send a plain `EXIT PERFORM` of that loop past all that follows it. **The PERFORM meant is the innermost one**: GR5
  defines its target as "the most closely preceding, and as yet unterminated, inline PERFORM statement", and an exception-checking PERFORM has no
  next cycle, which the nested loop has. So in the nested loop EXIT PERFORM leaves the loop and CYCLE goes to its next cycle; directly in the
  exception-checking PERFORM (its imperative-statement-1 or any of its phrases) EXIT PERFORM leaves it by way of FINALLY, and CYCLE is refused
  (COBOL1604). <!-- maintainers: Witness: `conformance:cases/14.9.14-EXIT/exit_leaves_when_from_any_nesting`. -->
