      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c22-format3-in-method
      *> rules: [SR-14.2.2-12]
      *> portable: unverified
      *>---
      *> ISO §2023:14.2.2 SR12 — an object-oriented format (Format 3)
      *> procedure division in a METHOD definition.
      *> RULE (14.2.2 SR12): "Format 3 may be specified in a source
      *> element if and only if that source element is a factory
      *> definition, an instance definition, or an interface definition,
      *> but not in a method definition."
      *> cite.py --check 14.2.2 "Format 3 may be specified in a source
      *>   element if and only if that source element is a factory
      *>   definition, an instance definition, or an interface
      *>   definition, but not in a method definition"
      *>   -> OK  §2023:14.2.2 SR12  (Syntax rules)
      *> Factory method OUTER of class L1C22R has a Format 3 procedure
      *> division (14.2.1: PROCEDURE DIVISION. { method-definition }
      *> ...): it holds method definition INNER. SR12 excludes Format 3
      *> in a method definition even though the method sits inside a
      *> factory definition. Formats 1 and 2 have no method-definition,
      *> so no other reading makes this legal; the rule is a
      *> general-format / pure-syntax rule, so a parse-level
      *> diagnostic is the expected witness. Moving INNER out beside
      *> OUTER (both directly in the factory) yields a valid class.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1C22R.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. OUTER.
       PROCEDURE DIVISION.
       METHOD-ID. INNER.
       PROCEDURE DIVISION.
           DISPLAY "INNER".
       END METHOD INNER.
       END METHOD OUTER.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS L1C22R.
      *>--- test
      *> id: l1c22-format3-in-program
      *> rules: [SR-14.2.2-12]
      *> portable: unverified
      *>---
      *> ISO §2023:14.2.2 SR12 — an object-oriented format (Format 3)
      *> procedure division in a PROGRAM definition.
      *> RULE (14.2.2 SR12): "Format 3 may be specified in a source
      *> element if and only if that source element is a factory
      *> definition, an instance definition, or an interface definition,
      *> but not in a method definition."
      *> cite.py --check 14.2.2 "Format 3 may be specified in a source
      *>   element if and only if that source element is a factory
      *>   definition, an instance definition, or an interface
      *>   definition, but not in a method definition"
      *>   -> OK  §2023:14.2.2 SR12  (Syntax rules)
      *> Program L1C22Q's procedure division is Format 3 (14.2.1:
      *> PROCEDURE DIVISION. { method-definition } ...): it holds the
      *> method definition SHOWIT. A program definition is not one of
      *> the three source elements SR12 permits. Formats 1 and 2 have no
      *> method-definition, so no other reading makes this legal; the
      *> rule is a general-format / pure-syntax rule, so a parse-level
      *> diagnostic is the expected witness.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C22Q.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWIT.
       PROCEDURE DIVISION.
           DISPLAY "M".
       END METHOD SHOWIT.
       END PROGRAM L1C22Q.
      *>--- test
      *> id: l1c22-factory-pd-not-format3
      *> rules: [SR-14.2.2-13]
      *> portable: unverified
      *>---
      *> ISO §2023:14.2.2 SR13 — a statement directly in the procedure
      *> division of a FACTORY definition
      *> (not in a method definition).
      *> RULE (14.2.2 SR13): "A procedure division in an interface
      *> definition, an instance definition, or a factory definition
      *> that is not in a method definition shall be an object-oriented
      *> format procedure division."
      *> cite.py --check 14.2.2 "shall be an object-oriented format
      *>   procedure division" -> OK  §2023:14.2.2 SR13  (Syntax rules)
      *> The procedure division below is PROCEDURE DIVISION. followed by
      *> a sentence (DISPLAY), i.e. Format 2, not Format 3 (14.2.1:
      *> PROCEDURE DIVISION. [ { method-definition } ... ]). By
      *> construction any non-Format-3 procedure division here also
      *> breaks the converse rule 14.2.2 SR10 (cite.py --check 14.2.2
      *> "Formats 1 and 2 may be specified in a source element if and
      *> only if that source element is a function definition" -> OK
      *> §2023:14.2.2 SR10); the two rules state one restriction from both
      *> sides. Removing the DISPLAY sentence yields a valid unit. This
      *> is a general-format / pure-syntax rule, so a parse-level
      *> diagnostic is the expected witness.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1C22T.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
           DISPLAY "FAC".
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS L1C22T.
      *>--- test
      *> id: l1c22-interface-pd-not-format3
      *> rules: [SR-14.2.2-13]
      *> portable: unverified
      *>---
      *> ISO §2023:14.2.2 SR13 — a statement directly in the procedure
      *> division of an INTERFACE definition
      *> (not in a method definition).
      *> RULE (14.2.2 SR13): "A procedure division in an interface
      *> definition, an instance definition, or a factory definition
      *> that is not in a method definition shall be an object-oriented
      *> format procedure division."
      *> cite.py --check 14.2.2 "shall be an object-oriented format
      *>   procedure division" -> OK  §2023:14.2.2 SR13  (Syntax rules)
      *> The procedure division below is PROCEDURE DIVISION. followed by
      *> a sentence (DISPLAY), i.e. Format 2, not Format 3 (14.2.1:
      *> PROCEDURE DIVISION. [ { method-definition } ... ]). By
      *> construction any non-Format-3 procedure division here also
      *> breaks the converse rule 14.2.2 SR10 (cite.py --check 14.2.2
      *> "Formats 1 and 2 may be specified in a source element if and
      *> only if that source element is a function definition" -> OK
      *> §2023:14.2.2 SR10); the two rules state one restriction from both
      *> sides. Removing the DISPLAY sentence yields a valid unit. This
      *> is a general-format / pure-syntax rule, so a parse-level
      *> diagnostic is the expected witness.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C22U.
       PROCEDURE DIVISION.
           DISPLAY "IFC".
       END INTERFACE L1C22U.
      *>--- test
      *> id: l1c22-object-pd-not-format3
      *> rules: [SR-14.2.2-13]
      *> portable: unverified
      *>---
      *> ISO §2023:14.2.2 SR13 — a statement directly in the procedure
      *> division of an INSTANCE definition (OBJECT)
      *> (not in a method definition).
      *> RULE (14.2.2 SR13): "A procedure division in an interface
      *> definition, an instance definition, or a factory definition
      *> that is not in a method definition shall be an object-oriented
      *> format procedure division."
      *> cite.py --check 14.2.2 "shall be an object-oriented format
      *>   procedure division" -> OK  §2023:14.2.2 SR13  (Syntax rules)
      *> The procedure division below is PROCEDURE DIVISION. followed by
      *> a sentence (DISPLAY), i.e. Format 2, not Format 3 (14.2.1:
      *> PROCEDURE DIVISION. [ { method-definition } ... ]). By
      *> construction any non-Format-3 procedure division here also
      *> breaks the converse rule 14.2.2 SR10 (cite.py --check 14.2.2
      *> "Formats 1 and 2 may be specified in a source element if and
      *> only if that source element is a function definition" -> OK
      *> §2023:14.2.2 SR10); the two rules state one restriction from both
      *> sides. Removing the DISPLAY sentence yields a valid unit. This
      *> is a general-format / pure-syntax rule, so a parse-level
      *> diagnostic is the expected witness.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1C22S.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
           DISPLAY "OBJ".
       END OBJECT.
       END CLASS L1C22S.
      *>--- test
      *> id: l1c22_returning_three_arms
      *> rules: [SR-14.2.2-4]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:14.2.2 SR4 — RETURNING in a program definition, a program
      *> prototype and a method definition, each delivering its value.
      *> RULE (14.2.2 SR4): "The RETURNING phrase may be specified in a
      *> method definition, a program definition, or a program
      *> prototype."
      *> cite.py --check 14.2.2 "The RETURNING phrase may be specified
      *>   in a method definition, a program definition, or a program
      *>   prototype" -> OK  §2023:14.2.2 SR4  (Syntax rules)
      *> cite.py --check 14.2.3 "Data-name-2 is the name used in the
      *>   function, method, or program for the result that is returned
      *>   to the activating element" -> OK  §2023:14.2.3 GR6
      *> One arm per permitted source element; each value is computed by
      *> the activated element into its RETURNING item and delivered to
      *> the activating element (14.2.3 GR6), so a rejected or ignored
      *> RETURNING phrase leaves the receiver at its VALUE 0.
      *> DERIVATION of every output line:
      *>  R1: program DEFINITION L1C22B, PROCEDURE DIVISION USING L-N
      *>      RETURNING L-R, computes L-R = L-N * 2 with W-N = 7:
      *>      R1=000014.
      *>  R2: program PROTOTYPE L1C22P (IS PROTOTYPE) declares USING L-N
      *>      RETURNING L-R; CALL L1C22P through the REPOSITORY PROGRAM
      *>      specifier activates the in-group definition with the same
      *>      externalized name, L1C22C AS "L1C22P", which computes
      *>      L-R = L-N + 100 with W-N = 7: R2=000107.
      *>  R3: factory METHOD TWICE of class L1C22K, PROCEDURE DIVISION
      *>      USING L-N RETURNING L-R, L-R = L-N * 2; INVOKE ... USING
      *>      W-M (21) RETURNING W-R: R3=000042.
      *>  R4: the same method through inline invocation L1C22K ::
      *>      "TWICE" with W-K = 50; its value is the returning item:
      *>      R4=000100.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C22P IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       01 L-R PIC 9(6).
       PROCEDURE DIVISION USING L-N RETURNING L-R.
       END PROGRAM L1C22P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C22A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM L1C22P
           CLASS L1C22K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9(4) VALUE 7.
       01 W-M PIC 9(4) VALUE 21.
       01 W-K PIC 9(4) VALUE 50.
       01 W-R PIC 9(6) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "L1C22B" USING W-N RETURNING W-R
           DISPLAY "R1=" W-R
           MOVE 0 TO W-R
           CALL L1C22P USING W-N RETURNING W-R
           DISPLAY "R2=" W-R
           MOVE 0 TO W-R
           INVOKE L1C22K "TWICE" USING W-M RETURNING W-R
           DISPLAY "R3=" W-R
           MOVE 0 TO W-R
           MOVE L1C22K :: "TWICE" (W-K) TO W-R
           DISPLAY "R4=" W-R
           STOP RUN.
       END PROGRAM L1C22A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C22B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       01 L-R PIC 9(6).
       PROCEDURE DIVISION USING L-N RETURNING L-R.
       P-MAIN.
           COMPUTE L-R = L-N * 2
           GOBACK.
       END PROGRAM L1C22B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C22C AS "L1C22P".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       01 L-R PIC 9(6).
       PROCEDURE DIVISION USING L-N RETURNING L-R.
       P-MAIN.
           COMPUTE L-R = L-N + 100
           GOBACK.
       END PROGRAM L1C22C.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1C22K.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       01 L-R PIC 9(6).
       PROCEDURE DIVISION USING L-N RETURNING L-R.
       P-MAIN.
           COMPUTE L-R = L-N * 2.
       END METHOD TWICE.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS L1C22K.
