---- MODULE Contract ----
\* sync: 8264b8f5348c5390fae039161eae9a97a3b76b78
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@8264b8f
\* anchor accepted: verification/model.k:5@8264b8f
\* anchor post: verification/model.k:5@8264b8f
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,5,6,8,9,10,12,14,17,18,21,22,24,30,34}
Observed == {1,2,5,6,8,9,10,12,14,17,18,21,22,24,30,34}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@8264b8f
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
