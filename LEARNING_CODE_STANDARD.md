# Simple English for learning

Date: 2026-10-11. The user requested ASD-STE100 Simplified Technical English for code explanations.

Update: 2026-10-12. The user extended this rule to all project explanations.

## Scope

Apply this rule to files we create or change for this learning project.
This includes Terraform HCL, Terragrunt HCL, Kubernetes YAML, Kustomize files, Argo CD files, scripts, and workflows.
Apply the writing rules to chat replies, task records, teaching documents, guides, and review prompts.
Apply the rules to new text and text that you change.
Keep historical evidence, quoted source text, and generated source files unchanged.

Use the writing rules and dictionary in [ASD-STE100](https://www.asd-ste100.org/STE_faq.html).
Keep code identifiers, command names, and API field names exact.
Explain these technical names when you first use them.
These project checks do not certify full conformance to the standard.

## Write the explanation next to the code

- Start each file with its purpose and its place in the exercise.
- Explain each block, field, expression, command, and value that affects the result.
- Explain where each input comes from.
- Explain what each output means.
- Explain dependencies, units, defaults, and selected versions.
- Explain scope, such as the selected cluster, namespace, repository, or directory.
- Explain deletion and replacement effects before the related code.
- Use a short paragraph when one sentence cannot explain the behavior.
- Explain block ends when this helps the reader follow nested code.

The reader must understand the code without opening another guide.
Use a separate guide for exercises, command sequences, and longer background information.

## Use simple English

- Keep each sentence to 20 words or fewer where practical.
- Give one instruction in each sentence.
- Use active sentences and direct instructions.
- Use the same technical term for the same item.
- Define a new technical term before you use it without explanation.
- State the actual behavior. Do not describe a result that has not been verified.
- Avoid abbreviations unless you define them or they are exact code identifiers.

ASD-STE100 includes controlled word meanings and grammar rules.
Sentence length alone does not establish conformance.
Review words and grammar as well as sentence length.

## Use comments that the file format supports

| File type | Method |
| --- | --- |
| Terraform or Terragrunt HCL | Use # comments above code. Use short comments at block ends when useful. |
| Kubernetes, Kustomize, Argo CD, or workflow YAML | Use # comments above fields. Explain list items and document boundaries. |
| PowerShell | Use # comments or a block comment. Explain native command exit codes. |
| Bash | Use # comments. Keep the interpreter line first. |
| Dockerfile | Use # comments above instructions. Explain build stages and runtime effects. |
| JSON | Use a separate field guide. Standard JSON does not permit comments. |
| Generated file | Keep the generator's output intact. Add a field guide and link it from the exercise. |

Preserve reference context and historical execution evidence. Clearly label any user-requested naming adaptation.
Apply this rule when we create their working variants.

## Teach each stage

Add a topic-specific Teacher.md document beside the stage's README.
For Stage 1, use Terraform Teacher.md.
Future examples include Terragrunt Teacher.md and Argo CD Teacher.md.
Start with the learning goal and the reading order.
Explain why each concept matters before introducing its commands.
Connect every stage file to its role.
Guide the learner through prediction, execution, observation, and explanation.
Include common mistakes, recovery steps, and checks of understanding.
Link the lesson to the stage checklist and task evidence.
Update the lesson when related code changes.

## Teach with diagrams

Add a Mermaid flowchart when it makes a teaching concept easier to follow.
Use diagrams for request paths, resource management, command order, or failure recovery.
Use short labels. Define new terms in the text beside the diagram.
Explain the arrows and the boundaries between tools.
Mark proposed systems as targets. Do not present a diagram as proof of deployment.
Keep the explanations based on ASD-STE100. A diagram supports the explanation.
Update diagrams when the related code or architecture changes.

## Prepare readable copies

During assistant-run lab work, refresh readable copies after creating a plan or changing state.
Use Readable Files for plan views.
Use Readable State Files for state views and commented learning copies.
The assistant runs the inspection script before handing over the result.
Keep generated copies outside Git.
The optional inspection command remains available for the learner's own practice.

## Check the result

1. Compare the executable code before and after a comment-only change.
2. Run the applicable formatter and syntax validator.
3. Confirm that comments describe the actual code.
4. Update the task record and link the explanation.
5. Record any unverified claim as a planned check.

## Example

```hcl
# Select the local context named "minikube".
# This setting takes precedence over the kubeconfig's current context.
config_context = "minikube"
```
