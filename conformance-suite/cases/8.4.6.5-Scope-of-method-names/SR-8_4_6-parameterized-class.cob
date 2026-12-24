*>--- conformance-case
*> id: SR-8_4_6-parameterized-class
*> rules: [SR-8.4.6.5-p2, SR-8.4.6.10-p1]
*> accept: {from: 2023}
*> requires: [A.4.10]
*> source-format: free
*>---
*> kb/Work PB759 -- PARAMETERIZED classes and interfaces, and their EXPANSION.  ISO 11.3.2 and 11.6.2
*> print `[ USING { parameter-name-1 } ... ]` on the CLASS-ID and INTERFACE-ID paragraphs, and 12.3.8.2
*> prints the class-specifier / interface-specifier `[ EXPANDS name USING { class | interface } ... ]`.
*> Before PB759 neither parsed: `CLASS-ID. C-N USING P.` was COBOL0307 "a period may be missing".
*>   PB759HOLD-N  USING ELEM   -- a parameterized class: instance data typed by the formal, a factory
      *>                              counter, and an INVOKE through the formal-typed reference
      *>   PB759LOUD-N  INHERITS B USING B -- the formal in the INHERITS position (11.3.4 GR6: a parameter-name
      *>                              may be specified wherever an object-class-name is permitted)
      *>   PB759IPUT-N  USING T      -- a parameterized interface, expanded in TWO source elements under ONE name
      *>   PB759HOLD-LOUD          -- an expansion whose actual parameter is itself an expansion
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  12.3.8.4 GR5: "The class object-class-name-1 is created from the
      *> parameterized class object-class-name-2 by replacing each specification of the formal parameter by
      *> the corresponding actual parameter", and 9.3.12: "An expansion of a parameterized class is treated in
      *> all respects the same as if it were a class that is not a parameterized class".  So PB759HOLD-BOX is
      *> PB759HOLD-N with ELEM read as PB759BOX-N: PUT stores B, SHOW-IT invokes PB759BOX-N's SHOW -> "BOX 042";
      *> PB759HOLD-TXT the same over PB759TXT-N -> "TXT".  PB759LOUD-BOX INHERITS PB759BOX-N, so SETV is the
      *> inherited method and SHOW is the OVERRIDE, which displays LOUD and then INVOKEs SUPER -> "LOUD" /
      *> "BOX 007"; PB759HOLD-LOUD holds that object and SHOW-IT dispatches to the same override (9.3.6
      *> runtime-class dispatch) -> "LOUD" / "BOX 007".  9.3.12: each expansion "has its own factory object
      *> and is completely separate from any other instance of the same parameterized class" -> BUMP counts
      *> 1, 2 on PB759HOLD-BOX and starts again at 1 on PB759HOLD-TXT and PB759HOLD-LOUD.  9.3.13: the two
      *> `INTERFACE PB759IPUT-BOX EXPANDS PB759IPUT-N USING PB759BOX-N` specifiers (PB759PUTTER-N's and PB759M-N's)
      *> name "the same interface instance", so the PB759PUTTER-N object that IMPLEMENTS the one is a valid
      *> value of P, typed by the other -> "PUTTER PUT" / "BOX 042".
*> Fails if the name of the parameterized class or of its parameter is unknown inside it, or stands for another class.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB759BOX-N INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. SETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 NUM PIC 9(3).
       PROCEDURE DIVISION USING NUM.
           MOVE NUM TO V.
       END METHOD SETV.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  V-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE V TO V-E
           DISPLAY "BOX " V-E.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB759BOX-N.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB759TXT-N INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "TXT".
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB759TXT-N.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB759IPUT-N USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING X.
       END METHOD PUT.
       END INTERFACE PB759IPUT-N.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB759HOLD-N INHERITS FROM BASE USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS ELEM.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "COUNT " CNT-E.
       END METHOD BUMP.
       END FACTORY.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM USAGE OBJECT REFERENCE ELEM.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE ELEM.
       PROCEDURE DIVISION USING X.
           SET ITEM TO X.
       END METHOD PUT.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           INVOKE ITEM "SHOW".
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS PB759HOLD-N.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB759LOUD-N INHERITS B USING B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS B.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "LOUD".
           INVOKE SUPER "SHOW".
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB759LOUD-N.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB759PUTTER-N INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB759BOX-N
           INTERFACE PB759IPUT-N
           INTERFACE PB759IPUT-BOX EXPANDS PB759IPUT-N USING PB759BOX-N.
       OBJECT.
           IMPLEMENTS PB759IPUT-BOX.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE PB759BOX-N.
       PROCEDURE DIVISION USING X.
           DISPLAY "PUTTER PUT".
           INVOKE X "SHOW".
       END METHOD PUT.
       END OBJECT.
       END CLASS PB759PUTTER-N.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB759M-N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB759BOX-N
           CLASS PB759TXT-N
           CLASS PB759HOLD-N
           CLASS PB759LOUD-N
           CLASS PB759PUTTER-N
           INTERFACE PB759IPUT-N
           CLASS PB759HOLD-BOX EXPANDS PB759HOLD-N USING PB759BOX-N
           CLASS PB759HOLD-TXT EXPANDS PB759HOLD-N USING PB759TXT-N
           CLASS PB759LOUD-BOX EXPANDS PB759LOUD-N USING PB759BOX-N
           CLASS PB759HOLD-LOUD EXPANDS PB759HOLD-N USING PB759LOUD-BOX
           INTERFACE PB759IPUT-BOX EXPANDS PB759IPUT-N USING PB759BOX-N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B  USAGE OBJECT REFERENCE PB759BOX-N.
       01 T  USAGE OBJECT REFERENCE PB759TXT-N.
       01 L  USAGE OBJECT REFERENCE PB759LOUD-BOX.
       01 HB USAGE OBJECT REFERENCE PB759HOLD-BOX.
       01 HT USAGE OBJECT REFERENCE PB759HOLD-TXT.
       01 HL USAGE OBJECT REFERENCE PB759HOLD-LOUD.
       01 P  USAGE OBJECT REFERENCE PB759IPUT-BOX.
       PROCEDURE DIVISION.
           INVOKE PB759BOX-N "NEW" RETURNING B.
           INVOKE B "SETV" USING 42.
           INVOKE PB759TXT-N "NEW" RETURNING T.
           INVOKE PB759HOLD-BOX "NEW" RETURNING HB.
           INVOKE HB "PUT" USING B.
           INVOKE HB "SHOW-IT".
           INVOKE PB759HOLD-TXT "NEW" RETURNING HT.
           INVOKE HT "PUT" USING T.
           INVOKE HT "SHOW-IT".
           INVOKE PB759LOUD-BOX "NEW" RETURNING L.
           INVOKE L "SETV" USING 7.
           INVOKE L "SHOW".
           INVOKE PB759HOLD-LOUD "NEW" RETURNING HL.
           INVOKE HL "PUT" USING L.
           INVOKE HL "SHOW-IT".
           INVOKE PB759HOLD-BOX "BUMP".
           INVOKE PB759HOLD-BOX "BUMP".
           INVOKE PB759HOLD-TXT "BUMP".
           INVOKE PB759HOLD-LOUD "BUMP".
           INVOKE PB759PUTTER-N "NEW" RETURNING P.
           INVOKE P "PUT" USING B.
           STOP RUN.
       END PROGRAM PB759M-N.
