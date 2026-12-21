---- MODULE Contract ----
\* sync: 1dbd34be984efaafd461d934049e3774c0629723
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@1dbd34b
\* anchor accepted: verification/model.k:5@1dbd34b
\* anchor post: verification/model.k:5@1dbd34b
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {13}
Observed == {13}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@1dbd34b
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
