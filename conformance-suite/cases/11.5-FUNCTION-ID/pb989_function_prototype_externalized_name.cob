*>--- conformance-case
*> id: pb989_function_prototype_externalized_name
*> rules: [GR-11.5.4-2, GR-12.3.8.4-11, 2002-GR-12.2.7.3-11, 2014-GR-12.3.7.3-11]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> kb/Work PB989 - a REPOSITORY function entry activates the function whose EXTERNALIZED name it carries, and a
      *> function DEFINITION that merely shares the entry's WORD (and follows the caller) is not that function.
      *>
      *> DERIVATION. §2002:12.2.7.3 GR11, NOTE: "Literal-3, if specified, is the externalized name of the function
      *> prototype; otherwise, the externalized name is function-prototype-name-1." Both entries carry literal-3
      *> "PB989X", the name of a function definition specified previously (§2002:12.2.7.2 SR10), so GR11a applies to
      *> each: "if the externalized name of the function prototype is the externalized name of a function definition
      *> specified previously in the same compilation group, the details are taken from that function definition,
      *> which is the function that will be activated". PB989X (below the prototype, above the caller) is that
      *> definition: 7 * 3 = 21. The definition PB989W that FOLLOWS the caller shares the word PB989W of the first
      *> entry but is externalized "PB989W", so it is not activated (it would give 7 * 5 = 35). The entry is written
      *> with literal-3 because without it the externalized name would be PB989W, which GR11c resolves through the
      *> external repository, whose content the user's repository mechanism decides (§2002:8.13).
      *> Expected: W=0021 then V=0021.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB989W AS "PB989X" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       END FUNCTION PB989W.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB989X.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           COMPUTE L-R = L-X * 3.
           GOBACK.
       END FUNCTION PB989X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB989M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB989W AS "PB989X"
           FUNCTION PB989V AS "PB989X".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 7.
       01 WS-R PIC 9(4).
       01  WS-R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE WS-R = FUNCTION PB989W(WS-N).
           MOVE WS-R TO WS-R-E
           DISPLAY "W=" WS-R-E.
           COMPUTE WS-R = FUNCTION PB989V(WS-N).
           MOVE WS-R TO WS-R-E
           DISPLAY "V=" WS-R-E.
           STOP RUN.
       END PROGRAM PB989M1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB989W.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           COMPUTE L-R = L-X * 5.
           GOBACK.
       END FUNCTION PB989W.
