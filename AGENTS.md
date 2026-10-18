# Learning project instructions

## Language for all explanations

Use English based on ASD-STE100 Simplified Technical English for all explanations in this project.
This rule applies to chat replies, code comments, task records, teaching documents, guides, and review prompts.
Use short sentences. Give one instruction in each sentence.
Use active sentences. Use the same term for the same item.
Define technical terms when you first use them.
Keep code identifiers, commands, file paths, and quoted source text exact.
Explain technical names in the text beside them.
Follow [LEARNING_CODE_STANDARD.md](LEARNING_CODE_STANDARD.md) for the writing rules.
Apply this rule to new text and text that you change.
Keep historical evidence and generated source files unchanged.

## Code comments

The user requested explanations based on ASD-STE100 Simplified Technical English.
Follow [LEARNING_CODE_STANDARD.md](LEARNING_CODE_STANDARD.md) for code that you create or change.

Explain each meaningful line and block next to the code.
Define technical terms. Explain values, inputs, outputs, scope, and effects.
Use short sentences and consistent terms.
This rule includes HCL, Kubernetes, Kustomize, Argo CD, scripts, and workflows.

Use a field guide for formats that do not permit comments.
Use a field guide for generated files rather than changing generated output.

## Teaching documents

Create a topic-specific teaching document when implementing each learning stage.
Use filenames such as Terraform Teacher.md, Terragrunt Teacher.md, and Argo CD Teacher.md.
Put the lesson beside that stage's README and code.
Explain where to start, why the topic matters, what each file does, and how to practise.
Use a study route, defined terms, guided file reading, predictions, expected results, recovery, and understanding checks.
Use simple English based on ASD-STE100. Explain each code example.
Keep README concise and link it to the teaching lesson.
Update the lesson when related code or learning decisions change.
Add Mermaid flowcharts when they help explain architecture, dependencies, lifecycle, or failure recovery.
Use clear labels and short explanations based on ASD-STE100 beside each chart.
Explain arrow meanings and distinguish target architecture from observed deployment.
Use Order Processing Lab as the project name and order-processing-lab for example lab identifiers.
Keep observed execution separate from proposed practice.

### Teaching and review preference

Teach the lesson continuously. Do not interrupt teaching with quiz questions or requests for learner answers.
Explain examples, commands, results, and recovery directly.
Keep understanding questions in the completed teaching document for later review.
After delivering a lesson, provide a copyable ChatGPT review prompt with the exact teaching commit and file paths.
Include all pushed commits relevant to that topic in chronological order, with actual IDs and brief purposes.
Identify the latest published review revision. Do not use commit placeholders or present local-only commits as pushed.
Use earlier commits as learning history and the latest published files as the current lesson.
The user will ask ChatGPT to assess understanding separately.
Do not mark learner checkpoints complete from teaching delivery or agent execution.

## Readable generated files

After creating a saved Terraform plan or changing Terraform state during lab work, run inspect-generated-files.ps1.
Refresh the copies before handing the work back to the user.
Store plan views in Readable Files beside the stage code.
Store state views and commented state copies in Readable State Files.
Create the folders when required and keep their generated contents outside Git.
Keep the original plans and state unchanged during inspection.
Handle absent files by inspecting those that are available.
The user should receive prepared readable copies without requesting or running inspection each time.
Apply this convention to later stage inspection tools when their generated files need explanations.

## Commit and push preference

The user gave standing permission to stage and commit learning work in this repository.
Project-only preference, confirmed on 2026-10-12: save project files, stage changes, and create local commits without asking.
This preference applies only to this learning repository; do not change global skills or other projects to implement it.
On 2026-10-12, the user changed the push preference: ask before pushing.
Repository: https://github.com/cherrykrishcopilot2/handson-learning-technologies-locally
Review relevant changes and complete the necessary checks, then stage and commit to the current intended branch.
Do not ask for file-save, staging, or commit confirmation.
For reviewed changes to already tracked files, prefer a single Git commit command with explicit file paths.
Add new files to Git before their first commit. Keep unrelated user changes outside the commit.
Before pushing, identify the reviewed commit or commits and ask for push approval.
An earlier general push permission does not authorize a new push after this change.
Record the result in the task documentation and report the commit and push outcome.
System sandbox permissions still apply.

## Progress records

Update the relevant stage file under Goal and its task record under tracebility-doc.
Keep [goals index](<Goal/0) goals.md>) and [task index](<tracebility-doc/0) task.md>) consistent.
Agent execution does not prove that the learner completed a checkpoint.

These instructions record the current user requests.
They do not restore previous project instructions.

## Learning repository location

Keep all learning source, teacher documents, preparation evidence and task records in this repository.
If a chat starts from another project directory, select this repository before creating learning artifacts.
Use tracebility-doc/0) task.md as the active learning task index.
Use archive/learning-preparation for historical preparation copies. Do not create new learning staging folders in sibling projects.
Preserve generated cache and credential exclusions. The local installed Codex skill remains outside the repository.
