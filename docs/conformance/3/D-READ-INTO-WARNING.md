- **D-READ-INTO-WARNING — a successful READ with the INTO phrase that sets EC-I-O-WARNING to exist (§2023:14.9.30.4 GR4 against GR13 b) and c))**:
  GR13 c) executes "any implicit move resulting from the presence of an INTO phrase" where "no exception condition exists", and GR13 b) sends
  control "to the end of the READ statement" after a nonfatal one. GR4 gives the INTO phrase its meaning: "If the execution of a READ statement
  with the INTO phrase is successful, the result is equivalent to" a) "The same READ statement without the INTO phrase is executed" and then b)
  the move. A READ whose I-O status is a '0x' value other than '00' is successful, and it is the one that sets EC-I-O-WARNING.
  **The move is made**: GR13 describes the READ of GR4 a), whose end its b) and c) name, and the move of GR4 b) follows it. The other reading
  would leave identifier-1 unchanged after a READ with status '04', against GR4 and against GR5, which keeps the content of identifier-1 for an
  unsuccessful READ only. A NOT AT END or NOT INVALID KEY phrase is not executed once a procedure took the condition
  (D-NONFATAL-PROCEDURE-COMPLETION).
