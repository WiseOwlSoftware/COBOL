      *>--- conformance-case
      *> id: argument-without-factory-for-a-factory-active-class-formal
      *> rules: [2014-SR-14.8.1.2.1-4, 2002-SR-14.7.1.2.1-4,
      *>    GR-14.8.2.3.2-4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the argument
      *>    and the formal parameter are both described in the
      *>    compilation group"}
      *> control: strong14-byref-active-class-legal
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.2 rule 4 (§2014:14.8.1.2.1, §2002:14.7.1.2.1): for a
      *> formal parameter with the ACTIVE-CLASS phrase, under a) and b)
      *> alike, "the presence or absence of the FACTORY phrase is the same
      *> as in the formal parameter".
      *> Condition b): R and the argument AO are both described with the
      *> class and ONLY, but AO has not the FACTORY phrase of the formal
      *> parameter.
      *> A compiler that does not look at the FACTORY phrase of the formal
      *> parameter accepts the marked line. Fails if it is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26FAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A26FAC
           CLASS A26FAZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE A26FAC ONLY.
       01 X USAGE OBJECT REFERENCE A26FAC.
       01 AO USAGE OBJECT REFERENCE A26FAC ONLY.
       01 AP USAGE OBJECT REFERENCE A26FAC.
       01 AZ USAGE OBJECT REFERENCE A26FAZ ONLY.
       01 AF USAGE OBJECT REFERENCE FACTORY OF A26FAC ONLY.
       PROCEDURE DIVISION.
           INVOKE A26FAC "NEW" RETURNING R
           SET X TO R
           INVOKE R "M" USING AO
           DISPLAY "ACTIVE-CLASS"
<<         INVOKE R "MF" USING AO
           INVOKE R "N"
           GOBACK.
       END PROGRAM A26FAM.
       IDENTIFICATION DIVISION.
       CLASS-ID. A26FAC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           GOBACK.
       END METHOD M.
       METHOD-ID. MF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           DISPLAY "FACTORY FORMAL"
           GOBACK.
       END METHOD MF.
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 Y USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 YF USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 Q USAGE OBJECT REFERENCE A26FAC.
       PROCEDURE DIVISION.
           SET Q TO SELF
           INVOKE SELF "M" USING Y
           INVOKE SELF "MF" USING YF
           DISPLAY "METHOD".
       END METHOD N.
       END OBJECT.
       END CLASS A26FAC.
       IDENTIFICATION DIVISION.
       CLASS-ID. A26FAZ.
       END CLASS A26FAZ.
