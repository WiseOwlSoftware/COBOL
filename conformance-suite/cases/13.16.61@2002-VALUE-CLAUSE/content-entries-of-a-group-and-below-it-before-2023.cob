      *>--- conformance-case
      *> id: content-entries-of-a-group-and-below-it-before-2023
      *> rules: [2002-SR-13.16.61.2-11, 2014-SR-13.18.63.2-12]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR11 and §2014:13.18.63.2 SR12 stand under the
      *> heading "FORMATS 1 AND 2": "The VALUE clause shall not be
      *> specified at subordinate levels within this group." Format 5,
      *> the content-validation entry, is not one of them, so a group and
      *> the items below it may each have such entries. The group G, its
      *> group H and the item X have one each, and each one is applied
      *> (§2002:14.8.46.3 GR6c; §2014:14.9.46.3 GR6c):
      *>   1  "CDEF": no entry forbids a value, and nothing is raised;
      *>   2  "ABEF": X holds "AB", which its own entry forbids;
      *>   3  "CDGH": H holds "GH", which its own entry forbids;
      *>   4  "XYZT": the entry of G alone forbids it.
      *> Fails if a compiler refuses the entries below G, or applies the
      *> entries of one level only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CEVGB4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           88  VALUE "XYZT" IS INVALID.
           05  X PIC X(2).
               88  VALUE "AB" IS INVALID.
           05  H.
               88  VALUE "GH" IS INVALID.
               10  Y PIC X.
               10  Z PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  INVALID ON CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1"
           MOVE "CDEF" TO G
           VALIDATE G
           DISPLAY "2"
           MOVE "ABEF" TO G
           VALIDATE G
           DISPLAY "3"
           MOVE "CDGH" TO G
           VALIDATE G
           DISPLAY "4"
           MOVE "XYZT" TO G
           VALIDATE G
           DISPLAY "END"
           STOP RUN.
