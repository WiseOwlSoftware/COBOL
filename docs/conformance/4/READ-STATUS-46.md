---
order: 25
---
> ⚖ **DETERMINATION — a sequential READ whose I-O status is '46' takes neither the AT END nor the NOT AT END
> phrase (§2023:14.9.30.4 GR21 → GR24)**. GR21 sets '46' when "the previous READ or START
> statement for the file connector was unsuccessful" and says execution "proceeds as indicated in General rule 24".
> Read as "all of GR24", the pointer would run the AT END imperative and also overwrite GR21's own '46' with GR24
> a)'s '10'. **Wise Owl COBOL does not read it that way.** GR24's actions are conditioned on its own first words — "If,
> during the execution of the READ statement, the at end condition exists" — and '46' is not the at end condition:
> §2023:9.1.13.7 GR6 makes it a LOGIC ERROR, which §2023:9.1.13.1 defines as an unsuccessful execution "as a result of an
> improper sequence of input-output operations", while the at end condition is §2023:9.1.13.4's '10'/'14'. So the rule
> that governs is GR13 — "If neither an at end nor an invalid key condition occurs during the execution of a READ
> statement, the AT END phrase or the INVALID KEY phrase is ignored" — and GR13 b) transfers control through
> §2023:9.1.12's input-output exception processing (a USE declarative, then the end of the READ). GnuCOBOL and IBM
> Enterprise COBOL take the AT END phrase for the at end condition only. <!-- maintainers: The status→condition table is written
> once, in `CodeGen/Verbs/IoStatusClass.cs`, and the determination is
> pinned on all three organizations — both emitter arms — by `conformance:cases/14.9.30-READ/pb810_read_46_takes_no_at_end`. -->
>
> ⚖ **DETERMINATION — a sequential READ after a READ that a record lock refused is not given '46' (§2023:14.9.30.4 GR21
> beside GR10 a)).** The 2023 text says in GR21 that after an unsuccessful READ or START the next sequential READ "is
> unsuccessful and the I-O status is set to '46'", without an exception; 2002 and 2014 do not have the sentence. GR10 a)
> says of the record operation conflict condition: "The file position indicator is unchanged." The two cannot both have
> effect for the READ that follows a refused one: a position that is kept for a READ that must fail serves nothing.
> §2023:9.1.13.7 GR6 decides it: '46' is the status when "no valid next record has been established", and after a conflict
> the unchanged file position indicator still establishes one. So the READ is attempted again: '51' while the lock stands,
> the record when it is released, as at 2002 and 2014. <!-- maintainers: Pinned on the three organizations by `pb338_read_conflict_position`
> and `pb338_random_read_conflict_position`. -->
