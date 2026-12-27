- **D-DL2 — the SIZE of a dynamic-length RECEIVING operand is its maximum size**.
  §2023:8.5.1.10.4 fixes a dynamic-length item's size only where it is a SENDING operand or reference-modified —
  *"treated as a fixed-length data item whose length is the dynamic-length elementary item's current length"* — and
  for a receiving operand gives the new CONTENT (*"the new value becomes the content of the item"*), not a size.
  Two statements bound what they store or examine by the receiver's size: STRING (§2023:14.9.43.4 GR6/GR8, *"the number of
  character positions in the data item referenced by identifier-3"*) and UNSTRING without DELIMITED BY (§2023:14.9.48.4
  GR11b, *"the size of the current receiving area"*). **WiseOwl COBOL reads
  that size as the item's MAXIMUM size (§2023:8.5.1.10.1)**: an item "for which the number of character positions
  allocated to the data item may vary during program execution" can receive as many as it may hold. For STRING,
  GR7 (*"only the portion of the data item referenced by identifier-3 that was referenced during the execution
  of the STRING statement is changed"*) still governs, so the new length is the old content's, extended through
  the last position written, and a position between the old end and the pointer is a space — the character
  §2023:14.9.39.4 GR39 gives every position a dynamic-length item grows by. **Rejected reading:** the CURRENT length,
  which makes an empty dynamic-length item unwritable by STRING (every character an overflow) and makes UNSTRING
  examine zero characters. Written once for the emitters (`ReceivingStore.DynamicReceivingSize`, beside the one
  elementary character receiving store `ReceivingStore.Characters`) and read by STRING and, through the ONE receiver-size reader
  `ReceivingStore.CharacterPositions`, by UNSTRING's examination size
  (`ReceivingStore.ExaminationSize`). <!-- maintainers: witnessed by `conformance:cases/14.9.43-STRING/pb871_dynamic_length_receivers`
  (STRING into an empty item, into a longer one, through a grown gap and past the maximum; UNSTRING with and
  without DELIMITED BY) -->
  **ACCEPT format 1 fills no maximum.** §2014:14.9.1.3 GR4a and §2023:14.9.1.4 GR4a request additional data while *"the size of the
  receiving data item … exceeds the size of the transferred data"*, but a dynamic-length receiver has no size of its own to exceed it:
  *"the new value becomes the content of the item. The new length of the dynamic-length elementary item is determined by the length of
  new content"* (§2014:8.5.1.7.3, §2023:8.5.1.10.4; COBOL-2002 has no dynamic-length item). One transfer, which is
  the line as entered with no padding (A.1 item 5), that the item can hold is
  therefore the whole new content and gives the item its length, whatever its length was before. A transfer that exceeds the maximum is under
  §2014:14.9.1.3 GR4b and §2023:14.9.1.4 GR4b: an item with a content keeps the leftmost characters, *"truncated on the right"* at the
  maximum, and one of length zero is a zero-length item (§2014:8.5.4 and §2023:8.5.4, item 4), so *"all the characters of the transferred data
  are ignored"* and its length stays zero. An empty line has no characters and at the end of the input nothing is transferred, so the new
  content is empty and the length is zero
  (§2023:8.5.1.10.4: *"If the length of the sending operand is zero, no data is moved and the new length of the dynamic-length elementary item
  is set to zero"*). **Rejected readings:** the maximum as the size to fill, which reads the device to its end for an item without a LIMIT
  phrase; and the current length as the size, which makes every transfer exceed an empty item, so that no ACCEPT could give one a content. A transfer padded
  to 80 characters, as a receiver of fixed size has, is rejected too: it exceeds every maximum below 80, so an empty item of that kind would
  never take a line, and a user expects `ACCEPT NAME` to give the line.
  <!-- maintainers: The content is `AcceptSource.DeviceContent`'s; witnessed by `conformance:cases/14.9.1-ACCEPT/pb8091_accept_dynamic_length`,
  `conformance:cases/14.9.1@2014-ACCEPT-statement/2014-GR-14_9_1_3-4-dynamic` and
  `conformance:wiseowl/cases/14.9.1-ACCEPT/accept_dynamic_length_line_as_entered`. -->
  **SET of a condition-name is no part of this determination.** §2023:14.9.39.4 GR6 and GR7 and §2014:14.9.35.3 GR6 and GR7 ask the LENGTH
  of the conditional variable, not its size, and put no condition before the question: *"If the length of the conditional variable is zero,
  the SET statement leaves it unchanged"*. A dynamic-length item has a current length, *"the number of character positions in the content of
  the data item at any given time"* (§2014:8.5.1.7, §2023:8.5.1.10.1), so one of length zero keeps it and stores no VALUE literal
  (`SetNodes.Conditions`); one with a content takes the literal as its new content (§2014:8.5.1.7.3, §2023:8.5.1.10.4). <!-- maintainers: Witnessed by
  `conformance:cases/14.9.39-SET/set-condition-name-of-an-emptied-dynamic-item`. --> A MOVE does store into an empty dynamic-length item, because
  §2014:14.9.24.3 GR8 and §2023:14.9.25.4 GR8 send that item to §2014:8.5.1.7.3 and §2023:8.5.1.10.4.
  **An item in an element that the statement creates is of length zero.** A SET or an ACCEPT that refers to an element above the capacity of a
  dynamic-capacity table creates the element (§2014:8.5.1.6.3.2, §2023:8.5.1.9.3), and no rule gives the content that a dynamic-length item of it
  has before the statement stores: §2014:8.5.1.6.3.4 and §2023:8.5.1.9.5 initialize only items *"not referenced as receiving operands"*. WiseOwl COBOL
  gives it the length of the initial state of an item without a VALUE clause, zero (§2023:8.6.4), so the SET stores no literal in it. <!-- maintainers: Witnessed by
  `conformance:wiseowl/cases/14.9.39-SET/set-condition-name-of-a-new-dynamic-table-element`. -->
