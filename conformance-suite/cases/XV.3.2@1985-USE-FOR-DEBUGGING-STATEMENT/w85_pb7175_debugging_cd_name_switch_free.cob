      *>--- conformance-case
      *> id: w85_pb7175_debugging_cd_name_switch_free
      *> rules: [1985-FMT-XV.3.2.2]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014, use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> 85-only portable witness (kb/Work PB7175): the cd-name-1
      *> operand of the USE FOR DEBUGGING general format
      *> (§1985:XV.3.2.2, USE FOR DEBUGGING ON cd-name-1) is
      *> accepted: DBG1 monitors the communication description CDOUT.
      *> The other operands of the format are in
      *> w85_pb7024_debugging_forms_switch_free (identifier-1,
      *> file-name-1, procedure-name-1), w85_pb7024_debug_level2_forms
      *> (ALL REFERENCES OF) and
      *> w85_pb7024_debugging_all_procedures_switch_free (ALL
      *> PROCEDURES).
      *> Whether the debugging section runs is the object time
      *> switch's, which "cannot be addressed in the program; it is
      *> controlled outside the COBOL environment" (§1985:XV.1.3.4).
      *> So the section writes only SEEN, which nothing shows, and
      *> the line below is the same with the switch on or off. The
      *> program executes no message statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7175D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SEEN PIC X(30) VALUE SPACES.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG1 SECTION.
           USE FOR DEBUGGING ON CDOUT.
       D1-BODY.
           MOVE DEBUG-NAME TO SEEN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "CD NAME OPERAND ACCEPTED".
           STOP RUN.
