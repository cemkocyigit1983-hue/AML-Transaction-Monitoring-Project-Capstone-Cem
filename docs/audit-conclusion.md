# Final audit conclusion

## Prioritising unalerted customers for AML review

**Decision.** I would not adopt the tested ranking to allocate additional reviews or use it to expand the review list from 10 customers to 50. It produced no simulator-labelled findings at either capacity.

**What the test established.** In the simulated bank, 7,423 customers had transaction activity and no recorded alert during the review period. Of those, 74 had at least one simulator-labelled suspicious transaction, including 33 with a `mule_funnel` transaction. I could score 7,078 customers. I ranked the increase in known senders relative to each customer’s prior 30 days and the following day’s outflow relative to incoming funds, weighted the two indicators equally, and froze each customer’s strongest day before checking outcomes.

The first 10 reviews identified zero labelled customers. The next 40 added zero. Among the scored customers, 18 had mule-funnel activity on one of the two dates selected for them. All 18 ranked below the top 50. The rule therefore identified a relevant date for some customers but gave other customers higher priority.

**How to interpret zero.** A random draw from the full audit population had a 90.5% chance of finding zero customers with any suspicious-labelled transaction in 10 reviews and a 60.5% chance in 50 reviews. The frozen ranking showed no demonstrated advantage over random selection at these capacities. Zero findings were common enough under random selection that this test cannot establish underperformance either.

**What could change the ranking.** Sender IDs were missing on 68,243 of 940,132 incoming transfers. More complete IDs could change both the daily sender count and its 30-day average. The outflow measure compares two daily totals, so a customer paying from an existing balance can score highly. Different timing or weights could produce a different shortlist. A further 345 customers had no qualifying day with both indicators and could never enter either shortlist.

**Audit follow-up.** I would review a selection of the unalerted, labelled events to understand which transaction patterns the monitoring rules covered and why those events received no alert. If that work suggests a revised selection rule, I would freeze it and test it on fresh data before recommending a pilot. These findings apply to the purchased simulation and the review capacities tested.
