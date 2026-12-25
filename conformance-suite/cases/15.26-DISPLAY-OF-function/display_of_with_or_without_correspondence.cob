      *>--- conformance-case
      *> id: display_of_with_or_without_correspondence
      *> rules: [RV-15.26.4-2, RV-15.26.4-3, 2002-RV-15.21.3-2,
      *>    2002-RV-15.21.3-3, 2014-RV-15.23.3-2, 2014-RV-15.23.3-3,
      *>    2002-RV-15.5-T22.16, 2014-RV-15.6-T22.17, RV-15.6-T21.20]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:15.23.3 RV2: "If argument-2 is specified, the
      *> alphanumeric substitution character is returned for each
      *> national character in argument-1 that has no corresponding
      *> alphanumeric character representation." RV3: with argument-2
      *> omitted such a character gives an implementor-defined
      *> substitution character "and the EC-DATA-CONVERSION exception
      *> condition is set to exist".
      *>
      *> Which national characters have a correspondence is the
      *> implementor's (RV1), so the program asks the implementation
      *> and then holds it to its answer. The character is the last one
      *> of the national collating sequence, HIGH-VALUE. If the
      *> reference without argument-2 sets EC-DATA-CONVERSION, the
      *> character has none, and RV2 requires the reference with "*" to
      *> return * and the one with "#" to return #. If it sets nothing,
      *> the character has one, and argument-2 changes nothing: the
      *> three references return the same. Either way a reference with
      *> argument-2 sets no condition. Any other combination is wrong,
      *> and the line says which.
       >>TURN EC-DATA-CONVERSION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NC PIC N.
       01  R0 PIC X(8).
       01  R1 PIC X(8).
       01  R2 PIC X(8).
       01  E0 PIC X(31).
       01  E1 PIC X(31).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE HIGH-VALUE TO NC.
           SET LAST EXCEPTION TO OFF.
           MOVE FUNCTION DISPLAY-OF (NC) TO R0.
           MOVE FUNCTION EXCEPTION-STATUS TO E0.
           SET LAST EXCEPTION TO OFF.
           MOVE FUNCTION DISPLAY-OF (NC "*") TO R1.
           MOVE FUNCTION DISPLAY-OF (NC "#") TO R2.
           MOVE FUNCTION EXCEPTION-STATUS TO E1.
           IF E1 = SPACES
               DISPLAY "ARGUMENT-2 SETS NO CONDITION"
           ELSE
               DISPLAY "ARGUMENT-2 SETS A CONDITION".
           IF E0 = "EC-DATA-CONVERSION"
               PERFORM NO-CORRESPONDENCE
           ELSE
               PERFORM CORRESPONDENCE.
           STOP RUN.
       NO-CORRESPONDENCE.
           IF R1 = "*" AND R2 = "#"
               DISPLAY "CONVERSION OK"
           ELSE
               DISPLAY "SUBSTITUTION CHARACTER NOT RETURNED".
       CORRESPONDENCE.
           IF E0 = SPACES AND R1 = R0 AND R2 = R0
               DISPLAY "CONVERSION OK"
           ELSE
               DISPLAY "SUBSTITUTION WITHOUT CONDITION".
