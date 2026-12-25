*>--- conformance-case
*> id: communication_word_receive_as_a_data_name
*> rules: [2002-GR-A-p4]
*> flag: {kind: syntax, at: [2002], why: "8.3.1.1.3 p1 forbids a reserved word as a user-defined word, and this row lists the word as reserved"}
*> control: communication_word_as_a_data_name_control
*> requires: [communication-facility-removed-2014]
*> source-format: free
*>---
*> §2002:A p4: "8.9, Reserved words. Those that are unique to the communication
*> facility are: CD, DISABLE, EGI, EMI, ENABLE, END-RECEIVE, ESI, MESSAGE,
*> PURGE, QUEUE, RECEIVE, SEGMENT, SEND, SUB-QUEUE-1, SUB-QUEUE-2, SUB-QUEUE-3,
*> TERMINAL, and TEXT." They are in the list of §2002:8.9, and "Reserved words
*> shall not be used as system-names or user-defined words" (§2002:8.3.1.1.3
*> p1).
*> The program names a data item RECEIVE. The control is the same program with
*> the name CD-1. The tests of this group take the first word of the list, the
*> last one and a sample between them; a compiler that does not reserve the
*> word accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. COMWRD4.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RECEIVE PIC X. *> <<
PROCEDURE DIVISION.
M-1.
    DISPLAY "MAIN"
    STOP RUN.
