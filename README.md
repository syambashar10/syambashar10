# Mohd Soad Bin Bashar

AI and machine learning engineer in Doha, Qatar · BSc in Data Science and Artificial Intelligence, UDST

[Portfolio](https://syambashar10.github.io/) · [LinkedIn](https://www.linkedin.com/in/mohd-soad-bin-bashar-37a915302/) · [Email](mailto:basharsoad@gmail.com)

My work at Qatar Computing Research Institute covered two very different problems: how text edits affect watermark detection and how to make disaster imagery usable across datasets. At UDST I worked on clinical NLP and interpretable prediction. I also worked on event logistics at Lusail International Circuit.

## [GateShift](https://syambashar10.github.io/projects/gateshift/) · What happens when a train unloads at one gate?

Moving staff takes time. In this four-gate simulator, anyone switching gates loses a minute of service. Try **Metro surge** with 12 staff, then switch the forecast to **Last minute**. The crowd stays the same.

Across 400 synthetic matchdays, the forecast-based planner reduced queue time by **48.6% against fixed staffing** and **4.4% against reactive planning**. Most of the gain came from moving people. The second comparison isolates what the forecast added.

[Run the simulation](https://syambashar10.github.io/projects/gateshift/) · [Inspect the Python training code](https://github.com/syambashar10/syambashar10.github.io/blob/main/projects/gateshift/train.py) · [Reproduce the benchmark](https://github.com/syambashar10/syambashar10.github.io/tree/main/projects/gateshift)

## Code worth exploring

| Project | Question | Implementation |
| --- | --- | --- |
| [DisasterBench](https://github.com/syambashar10/disaster-remote-sensing-benchmarking) | Can different satellite datasets share one evaluation pipeline? | Python loaders, annotation checks, common labels and geospatial exports |
| [HybridRAG](https://github.com/syambashar10/hybridrag-complaint-intelligence) | Which past complaints support a proposed category? | TF-IDF, FAISS, reciprocal rank fusion and a FastAPI service |
| [SmartHire](https://github.com/syambashar10/SmartHire-AI) | Where is the evidence for a skill in a CV? | Local Ollama inference, document parsing and source-linked retrieval |
| [Venue ML Lab](https://github.com/syambashar10/syambashar10.github.io/tree/venue-ml-lab-2026/projects/venue-ml-lab) | When should a search system ask for review? | Misspelling tests, retrieval thresholds and score distribution monitoring |

## Research with my teams

- **ICU sepsis prediction.** Compared XGBoost and LSTM at a six-hour horizon. The dashboard connected SHAP drivers with retrieved guidelines through a LangGraph workflow. Raising the alert threshold reduced false positives but missed more positive cases.
- **Clinical referral triage.** Evaluated four language models across six prompting strategies. The best accuracy was 73.4%, while macro F1 reached only 0.48. Checking performance by urgency level mattered.
- **Construction safety NLP.** Classified accident reports and retrieved similar incidents with MPNet. The retrieval pilot used six queries, so broader evaluation is still needed.

## Interactive analytics

[Handover risk](https://syambashar10.github.io/projects/handover-risk/) · [Revenue and receivables](https://syambashar10.github.io/projects/revenue-intelligence/) · [SQL case studies](analytics-lab/) · [Annotation toolkit](https://github.com/syambashar10/disaster-dataset-annotation-toolkit)
