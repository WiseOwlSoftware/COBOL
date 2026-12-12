*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1425_qualified_super
*> rules: [SR-8.4.3.1.3-7, SR-8.4.3.8.3-3, SR-8.4.3.8.3-4, SR-8.4.3.8.3-6, GR-8.4.3.8.4-4, FMT-8.4.3.8.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1425 - the qualified predefined object reference `object-class-name-1 OF SUPER`.
      *>
      *> THE RULE. ISO/IEC 1989:2023 8.4.3.8.2 prints { SELF | [ object-class-name-1 OF ] SUPER } (SELF, OF, SUPER
      *> underlined). 8.4.3.8.3 SR6: "If the INHERITS clause of the containing class definition specifies only one
      *> object-class-name, object-class-name-1 may be specified"; SR4: it "shall be the name of a class specified in
      *> the INHERITS clause of the containing class definition"; 8.4.3.8.4 GR4: "If object-class-name-1 is
      *> specified, the search for the method shall include only those methods defined for object-class-name-1".
      *> The INVOKE statement and the inline invocation share the receiver (8.4.3.4.4 GR1), so both spellings appear.
      *>
      *> THE CLASSES. PB1425A defines SPEAK and NAME. PB1425B INHERITS FROM PB1425A and overrides SPEAK. PB1425C
      *> INHERITS FROM PB1425B and overrides SPEAK again; its SPEAK writes PB1425B OF SUPER, the class its own
      *> INHERITS clause names.
      *>
      *> EXPECTED OUTPUT (the program makes a PB1425C and invokes SPEAK on it):
      *>   ANIMAL     PB1425C's SPEAK -> INVOKE PB1425B OF SUPER "SPEAK": the search covers the methods defined for
      *>   DOG        PB1425B (GR4), so PB1425B's SPEAK runs; it does INVOKE SUPER "SPEAK" (GR3: PB1425A's SPEAK,
      *>              ANIMAL) and then displays DOG.
      *>   PUPPY      PB1425C's SPEAK then displays PUPPY.
      *>   A-NAME     PB1425B OF SUPER :: "NAME" - an inline invocation through the qualified SUPER; NAME is defined
      *>              for PB1425B by inheritance from PB1425A (9.3.9: "The subclass has all the methods defined for
      *>              the inherited class definition"), and returns "A-NAME".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC USAGE OBJECT REFERENCE PB1425C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1425C "NEW" RETURNING OC
           INVOKE OC "SPEAK"
           GOBACK.
       END PROGRAM PB1425M.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "ANIMAL".
       END METHOD SPEAK.
       METHOD-ID. NAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC X(6).
       PROCEDURE DIVISION RETURNING LN.
           MOVE "A-NAME" TO LN.
       END METHOD NAME.
       END OBJECT.
       END CLASS PB1425A.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425B INHERITS FROM PB1425A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425A.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
           INVOKE SUPER "SPEAK".
           DISPLAY "DOG".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS PB1425B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425C INHERITS FROM PB1425B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425B.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 WN PIC X(6).
       PROCEDURE DIVISION.
           INVOKE PB1425B OF SUPER "SPEAK".
           DISPLAY "PUPPY".
           MOVE PB1425B OF SUPER :: "NAME" TO WN.
           DISPLAY WN.
       END METHOD SPEAK.
       END OBJECT.
       END CLASS PB1425C.
*>--- test
*> id: pb987_property_per_evaluation
*> rules: [SR-8.4.3.1.3-8, GR-8.8.4.13-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB987 - ISO 8.8.4.13 2): "Values are established for
      *> arithmetic expressions and functions if and when the conditions
      *> containing them are evaluated", and 8.8.4.13 1): a hierarchical
      *> level stops as soon as its truth value is determined. An object
      *> property reference (8.4.3.9.4 1)) is the GET property method
      *> invoked "as though" by an INVOKE, so it is fetched at EACH
      *> evaluation of a repeated condition and NOT AT ALL when the
      *> short-circuit never reaches it. GET P counts its own activations
      *> (1, 2, 3 ...); GET Q reads the count without changing it.
      *>
      *> 1 PERFORM UNTIL P > 3: P answers 1,2,3,4 -> the body runs 3 times.
      *> 2 IF K > 50 AND P ...: the left side is false -> P is not fetched.
      *> 3 IF K = 3 OR P ...:  the left side is true  -> P is not fetched.
      *> 4 EVALUATE TRUE: WHEN P = 99 (P=5), WHEN P = 6 (P=6) matches, the
      *>   third WHEN is never processed (14.9.13.4 4)).
      *> 5 SEARCH WHEN E(IX) = P: P answers 7, 8, 9 against 1, 1, 9 -> 3.
      *> 6 VARYING I FROM 1 BY P: P is fetched at each augment (14.9.28.4
      *>   12)): 10, 11, 12, 13 -> I = 1, 11, 22, 34, 47 -> 4 iterations.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB987M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB987C
           PROPERTY P
           PROPERTY Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE PB987C.
       01 K PIC 99 VALUE 0.
       01 I PIC 99 VALUE 0.
       01 N PIC 99 VALUE 0.
       01 X PIC 9 VALUE 0.
       01 TBL.
          05 E PIC 99 OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB987C "NEW" RETURNING S.
           PERFORM UNTIL P OF S > 3 OR K > 8
               ADD 1 TO K
           END-PERFORM.
           DISPLAY "UNTIL K=" K " CNT=" Q OF S.
           IF K > 50 AND P OF S > 0
               DISPLAY "AND-TRUE"
           END-IF.
           IF K = 3 OR P OF S > 0
               DISPLAY "OR-TRUE"
           END-IF.
           DISPLAY "SHORT CNT=" Q OF S.
           EVALUATE TRUE
               WHEN P OF S = 99 DISPLAY "EV-1"
               WHEN P OF S = 6 DISPLAY "EV-2"
               WHEN P OF S = 7 DISPLAY "EV-3"
           END-EVALUATE.
           DISPLAY "EVALUATE CNT=" Q OF S.
           MOVE 01 TO E(1).
           MOVE 01 TO E(2).
           MOVE 09 TO E(3).
           MOVE 00 TO E(4).
           MOVE 00 TO E(5).
           SET IX TO 1.
           SEARCH E
               AT END DISPLAY "SEARCH-END"
               WHEN E(IX) = P OF S
                   SET X TO IX
                   DISPLAY "SEARCH IX=" X
           END-SEARCH.
           DISPLAY "SEARCH CNT=" Q OF S.
           PERFORM VARYING I FROM 1 BY P OF S UNTIL I > 40
               ADD 1 TO N
           END-PERFORM.
           DISPLAY "VARYING N=" N " I=" I " CNT=" Q OF S.
           GOBACK.
       END PROGRAM PB987M.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB987C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-P PIC 99.
       PROCEDURE DIVISION RETURNING LK-P.
       P-P.
           ADD 1 TO CNT.
           MOVE CNT TO LK-P.
           GOBACK.
       END METHOD.
       METHOD-ID. GET PROPERTY Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-Q PIC 99.
       PROCEDURE DIVISION RETURNING LK-Q.
       Q-P.
           MOVE CNT TO LK-Q.
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS PB987C.
*>--- test
*> id: pb399_format3_relation_legal_shapes
*> rules: [SR-8.4.3.1.3-9, GR-8.8.4.2.1-11, SR-14.9.13.3-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> The ISO §2023:8.8.4.2.2 FORMAT 3 relation shapes that are LEGAL, pinned at every surface that lowers to
      *> a relation — so moving that band out of ConditionBinder's relation arm and into the ONE
      *> BoundRelational checkpoint (kb/Work PB399) widened it to EVALUATE without rejecting legal source.
      *>
      *> §2023:8.8.4.2.1: "a relation condition involving operands of class message-tag, object, or pointer is a
      *> message-tag-object-or-pointer-reference relation condition."  Format 3 admits IS [NOT] EQUAL TO /
      *> = / <>, and §2023:8.8.4.2.3 SR5 requires both operands to be of one of those classes AND of the same
      *> category.  §2023:8.8.4.2.16: "The operands are equal if they reference the same address."
      *> §2023:8.4.3.10.1 makes NULL "a predefined address of class pointer", and §2023:8.4.3.10.3 SR1a admits it
      *> "in a pointer-or-object-reference relation condition" by name — so NULL rides on either side and
      *> is exempt from SR5's same-category test, having no category of its own.
      *> §2023:14.9.13.4 GR2 makes an EVALUATE selection pair a comparison "as if the corresponding relation
      *> condition were written", which is why the same four legs are written under EVALUATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399FMT3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A     PIC X(4) VALUE "ABCD".
       01 WS-P     USAGE POINTER.
       01 WS-Q     USAGE POINTER.
       01 WS-PP    USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET WS-P TO NULL.
           SET WS-Q TO NULL.
           SET WS-PP TO NULL.
      *> Two operands of class pointer, of the SAME category (§2023:8.8.4.2.1 GR11) — both set to the one
      *> predefined address, so they reference the same address and are equal (§2023:8.8.4.2.16).
           IF WS-P = WS-Q
               DISPLAY "PTR-EQ"
           ELSE
               DISPLAY "PTR-NE"
           END-IF.
      *> NULL on the object side of a data-pointer relation.
           IF WS-P = NULL
               DISPLAY "PTR-NULL"
           ELSE
               DISPLAY "PTR-NOT-NULL"
           END-IF.
      *> NULL against a PROGRAM-POINTER: Table 2 puts data-pointer, program-pointer and function-pointer in
      *> ONE class, so this is a Format 3 relation too and NULL is admissible in it.
           IF WS-PP = NULL
               DISPLAY "PPTR-NULL"
           ELSE
               DISPLAY "PPTR-NOT-NULL"
           END-IF.
      *> NOT EQUAL is Format 3's other operator.
           IF WS-P NOT = NULL
               DISPLAY "PTR-NE-NULL"
           ELSE
               DISPLAY "PTR-EQ-NULL"
           END-IF.
      *> The same two relations written as EVALUATE selection pairs (§2023:14.9.13.4 GR2).
           EVALUATE WS-P
               WHEN WS-Q
                   DISPLAY "EV-PTR-EQ"
               WHEN OTHER
                   DISPLAY "EV-PTR-NE"
           END-EVALUATE.
           EVALUATE WS-P
               WHEN NULL
                   DISPLAY "EV-PTR-NULL"
               WHEN OTHER
                   DISPLAY "EV-PTR-NOT-NULL"
           END-EVALUATE.
      *> A pointer that references a data item is not equal to the predefined NULL address.
           SET WS-P TO ADDRESS OF WS-A.
           IF WS-P = NULL
               DISPLAY "ADDR-NULL"
           ELSE
               DISPLAY "ADDR-NOT-NULL"
           END-IF.
           GOBACK.
END PROGRAM PB399FMT3.
*>--- test
*> id: pb1630_null_argument_crossing
*> rules: [SR-8.4.3.1.3-9, SR-8.4.3.10.3-1, GR-8.4.3.10.4-1, GR-8.4.3.10.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1630 - the predefined NULL written as an argument
      *> reaches a formal of class pointer or object reference as that
      *> formal's null value, BY CONTENT and BY VALUE, keyword-less or
      *> not, in all three activations that admit it: the program-
      *> prototype format CALL, the function activation, and INVOKE.
      *> RULE (8.4.3.1.2): NULL is an IDENTIFIER - "Format 8
      *> (predefined-address)" and "Format 6 (predefined-object)".
      *> RULE (8.4.3.10.3 SR1a): "If the class of the associated data
      *> item is pointer, it may be used only as a sending operand in an
      *> INITIALIZE or a SET statement; as an argument in a program-
      *> prototype format CALL statement, a function-prototype format
      *> function activation, or a method invocation".
      *> RULE (14.8.2.3.3): "If the formal parameter is of class pointer
      *> or an object reference described without the ACTIVE-CLASS
      *> phrase, the conformance rules shall be the same as if a SET
      *> statement were performed" - SET pointer TO NULL is valid.
      *> RULE (8.4.3.10.4 GR1): NULL "references a data item of category
      *> data-pointer that contains the null address", so the formal
      *> compares equal to NULL; GR3 is the program-pointer twin, and
      *> 8.4.3.7.4 GR1 gives the object reference "the null object
      *> reference value".
      *> RULE (14.9.4.3 SR22): "identifier-4 shall be of class numeric,
      *> object, or pointer" BY VALUE - NULL is identifier-4, so SR23's
      *> numeric-literal rule does not apply to it.
      *> cite.py --check 8.4.3.1.2 "Format 8 (predefined-address)"
      *>   -> OK  8.4.3.1.2
      *> cite.py --check 8.4.3.10.3 "as an argument in a program-
      *>   prototype format CALL statement, a function-prototype format
      *>   function activation, or a method invocation" -> OK 8.4.3.10.3
      *> cite.py --check 14.8.2.3.3 "If the formal parameter is of class
      *>   pointer or an object reference described without the
      *>   ACTIVE-CLASS phrase, the conformance rules shall be the same
      *>   as if a SET statement were performed" -> OK  14.8.2.3.3
      *> cite.py --check 8.4.3.10.4 "references a data item of category
      *>   data-pointer that contains the null address" -> OK 8.4.3.10.4
      *> cite.py --check 14.9.4.3 "If identifier-4 or its corresponding
      *>   formal parameter is specified with a BY VALUE phrase,
      *>   identifier-4 shall be of class numeric, object, or pointer."
      *>   -> OK  14.9.4.3 22)
      *> Before the fix BY CONTENT NULL compiled and the run died with
      *> EC-PROGRAM-ARG-MISMATCH at the callee's pointer formal, BY VALUE
      *> NULL was refused as a non-numeric literal-2, and INVOKE refused
      *> NULL at a pointer formal as "not yet carried".
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1630F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P USAGE POINTER.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING L-P RETURNING L-R.
           IF L-P = NULL MOVE "NULL" TO L-R ELSE MOVE "ADDR" TO L-R.
           GOBACK.
       END FUNCTION PB1630F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1630M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB1630F
           CLASS PB1630K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WP USAGE POINTER.
       01 WX PIC X.
       01 WS PIC X(4).
       01 WO USAGE OBJECT REFERENCE PB1630K.
       PROCEDURE DIVISION.
           SET WP TO ADDRESS OF WX
           CALL "PB1630P" AS NESTED USING BY CONTENT NULL
           CALL "PB1630P" AS NESTED USING BY CONTENT WP
           CALL "PB1630P" AS NESTED USING NULL
           CALL "PB1630V" AS NESTED USING BY VALUE NULL
           CALL "PB1630V" AS NESTED USING NULL
           CALL "PB1630Q" AS NESTED USING BY CONTENT NULL
           CALL "PB1630O" AS NESTED USING BY CONTENT NULL
           MOVE FUNCTION PB1630F(NULL) TO WS
           DISPLAY "F " WS
           MOVE FUNCTION PB1630F(WP) TO WS
           DISPLAY "F " WS
           INVOKE PB1630K "NEW" RETURNING WO
           INVOKE WO "TAKEP" USING BY CONTENT NULL
           INVOKE WO "TAKEP" USING NULL
           INVOKE WO "TAKEO" USING NULL
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1630P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       PROCEDURE DIVISION USING LP.
           IF LP = NULL DISPLAY "C NULL" ELSE DISPLAY "C ADDR".
           GOBACK.
       END PROGRAM PB1630P.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1630V.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       PROCEDURE DIVISION USING BY VALUE LP.
           IF LP = NULL DISPLAY "V NULL" ELSE DISPLAY "V ADDR".
           GOBACK.
       END PROGRAM PB1630V.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1630Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LQ USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING LQ.
           IF LQ = NULL DISPLAY "Q NULL" ELSE DISPLAY "Q ADDR".
           GOBACK.
       END PROGRAM PB1630Q.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1630O.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LO USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING LO.
           IF LO = NULL DISPLAY "O NULL" ELSE DISPLAY "O SET".
           GOBACK.
       END PROGRAM PB1630O.
       END PROGRAM PB1630M.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1630K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKEP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       PROCEDURE DIVISION USING LP.
           IF LP = NULL DISPLAY "IP NULL" ELSE DISPLAY "IP ADDR".
           GOBACK.
       END METHOD TAKEP.
       METHOD-ID. TAKEO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LO USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING LO.
           IF LO = NULL DISPLAY "IO NULL" ELSE DISPLAY "IO SET".
           GOBACK.
       END METHOD TAKEO.
       END OBJECT.
       END CLASS PB1630K.
