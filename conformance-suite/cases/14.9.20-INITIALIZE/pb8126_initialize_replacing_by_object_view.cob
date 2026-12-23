      *>--- conformance-case
      *> id: pb8126_initialize_replacing_by_object_view
      *> rules: [SR-14.9.20.3-4, GR-14.9.20.4-4, 2002-SR-14.8.19.2-3,
      *>    2014-SR-14.9.19.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8126. For object-reference "a SET statement with
      *> identifier-2 as the sending operand and an item of the
      *> specified category as the receiving operand shall be valid"
      *> (2002 14.8.19.2 SR3, 2014 14.9.19.2 SR3, 2023 14.9.20.3
      *> SR4). An object-view is an identifier (format 5, 2002 and
      *> 2014 8.4.2.1.1, 2023 8.4.3.1.2), and SET O TO Q AS PB8126A
      *> is valid: the view is of the class of O. So O takes the
      *> object Q references.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8126A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB8126A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8126M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB8126A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB8126A.
       01 Q USAGE OBJECT REFERENCE BASE.
       PROCEDURE DIVISION.
       MAIN-1.
           INVOKE PB8126A "NEW" RETURNING O
           SET Q TO O
           SET O TO NULL
           INITIALIZE O REPLACING OBJECT-REFERENCE DATA BY Q AS PB8126A
           IF O = Q DISPLAY "SAME" END-IF
           STOP RUN.
