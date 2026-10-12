# Learning project instructions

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
Keep observed execution separate from proposed practice.

## Readable generated files

Teach first and complete the hands-on work before generating readable copies.
Run inspect-generated-files.ps1 once at the end of the learning session.
Do not run inspection between lesson steps or treat it as a learning gate.
Store plan views in Readable Files beside the stage code.
Store state views and commented state copies in Readable State Files.
Create the folders when required and keep their generated contents outside Git.
Keep the original plans and state unchanged during inspection.
Handle absent files by inspecting those that are available.
If inspection fails, record that failure separately from the hands-on result.
Continue the lesson without making optional inspection block learning.
The user should receive prepared copies without requesting inspection each time.
Apply this convention to later stage inspection tools when needed.

## Progress records

Update the relevant stage file under Goal and its task record under tracebility-doc.
Keep [goals index](<../../../../Goal/0) goals.md>) and [task index](<tracebility-doc/0) task.md>) consistent.
Agent execution does not prove that the learner completed a checkpoint.

These instructions record the current user requests.
They do not restore previous project instructions.
