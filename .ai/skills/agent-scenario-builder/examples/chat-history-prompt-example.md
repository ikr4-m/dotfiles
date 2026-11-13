# Chat History and Implementation Plan Prompt Example

Use this prompt pattern when you want to build test scenarios based on earlier conversation discussion, a recently approved `implementation_plan.md`, or a pull request diff.

```markdown
/agent-scenario-builder

Source: Current chat history and implementation_plan.md
Runner: Playwright CDP

Instructions:
1. Run the Pre-Check Test first.
2. Scan the current conversation for modified routes, user roles, and core acceptance criteria.
3. Present the extracted test baseline for confirmation before writing the test spec.
4. If any required information is missing, trigger the Requirements Guard System and ask for clarification.
5. Keep the generated test spec in text format. Do not render PDF.
```
