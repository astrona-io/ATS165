# Starting Environment

The cluster has one control plane node and one worker node, `astro-ats-165-lab-010-02-01-worker`. The namespace `starfleet-165-010-02-01` holds the pod `scout` (label `app: scout`, container `nginx`). The pod has `nodeSelector: {tier: edge}`, and no node has that label, so the pod stays `Pending`.
