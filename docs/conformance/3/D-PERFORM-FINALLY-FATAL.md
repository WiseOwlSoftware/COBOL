- **D-PERFORM-FINALLY-FATAL — Exception-checking PERFORM — FINALLY on the fatal path (§2023:14.9.28.4, a GENUINE STANDARD DEFECT)**: NOTE 8 says "the
  end of the PERFORM statement includes the statements in a FINALLY phrase", while GR20's fatal branch routes an
  unresumed fatal condition to §2023:14.6.13.1.3 (abnormal termination), which never re-enters "the end of the PERFORM".
  The two cannot both hold. **Pinned choice: FINALLY runs on the NORMAL (and EXIT-PERFORM) fall-through path ONLY, NOT
  on the fatal abnormal-termination path.** (Realized structurally — a `CobolFatalException` unwinds past the inline
  FINALLY block.) Revisit only if the four-edition inventory surfaces a conformance test pinning the other reading.
