- **D-NONCONFORMING-ACTIVATION — under `--conformance-checking off` an activation whose argument or returning item does not
  conform crosses by the MOVE (§2023:4.2.2, §2023:14.2.3 GR9, §2023:9.3.6, kb/Work PB7520, PB7521)**: the suboption of
  §2023:4.2.2 suppresses the compile-time check of "the set of conformance rules specified in 14.8.2, Parameters and 14.8.3,
  Returning items, and in 9.3.8.2.3" (`cite.py --check "§2023:4.2.2"` → OK). It does not change what the run unit does with
  the activation, and the standard defines no result for one that does not conform. A typed INVOKE still locates its method
  by §2023:9.3.6 (§2023:14.9.23.4 GR7b), so a non-match raises EC-OO-METHOD with the checking off as with it on.
  The determination covers a pair §2023:9.3.6 matches but §2023:14.8.2 or §2023:14.8.3 does not admit. For an argument passed
  BY CONTENT, rule 4 d) admits a formal that "may be a receiving data item in a MOVE statement with the parameter of the
  invocation as a sending data item" (`§2023:9.3.6 GRL3.4d`, OK). For a numeric formal, though, §2023:14.2.3 GR9 fills the
  record by "a COMPUTE statement without the ROUNDED phrase", which an alphanumeric, alphanumeric-edited, numeric-edited or
  national argument is no operand of. For a returning item, rule 7 admits a method returning item that "may be a sending
  item in a MOVE statement" (`§2023:9.3.6 GRL3.7`, OK). §2023:14.8.3.3, though, delivers only between two items of one
  description. **Determination:** the crossing is the MOVE the match proved valid.
  - The argument is moved into the formal's record (`ElementaryMoveConverter.Convert`, with the method owner's numeric
    profile). So `PIC X(4)` "0042" BY CONTENT into `PIC 9(4)` is 0042, "123456" into `PIC 9(4)` is 3456, and `PIC ZZ9.99`
    "  1.50" is de-edited to 0001.
  - The method's returning item is received unchanged into a temporary of its own description (§2023:8.4.3.4.4 GR1's
    inline temporary). It is then moved to identifier-4, which was identified at the start of the statement (§2023:14.9.23.4
    GR7a; `BoundInvoke.ReturningVia`).
  - COBOL-2002 binds a method by its name alone (§2002:9.3.5) and asks no match. Every nonconforming elementary returning
    item takes the same route; one no MOVE admits transfers the sender's characters, as the converter does.
  - A BY REFERENCE pair shares the argument's storage, so the formal reads and writes those character positions as its own
    description (the CALL lane's rule; D-85-ARGUMENT-BREACH is its 1985 face).
  - Witness: `conformance:wiseowl/cases/9.3.6-Method-invocation/pb7521_checking_off_moves_the_value`.
