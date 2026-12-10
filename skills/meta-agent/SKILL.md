---
name: meta-agent
description: Create or update custom agents for Codex and GitHub Copilot. Use when asked to create, scaffold, or revise an agent or its role, tools, or instructions. Covers Codex TOML and Copilot .agent.md files.
---

# Create Agent

Use the guide for the target host to choose the file location, profile format,
and validation steps.

- [Codex agent guide](references/codex/agents.md) for TOML roles.
- [GitHub Copilot agent guide](references/github/agents.md) for `.agent.md` profiles.

## When to Use This Skill

- User asks to "create an agent", "make an agent", or "new agent file"
- User wants to add a specialized persona to their GitHub Copilot setup
- User needs help structuring an agent with proper persona definition
- User wants to understand the separation between agents, repository guidance, and skills

## Prerequisites

- Understanding of what role/persona the agent should embody
- Clear expertise areas and communication style
- Knowledge of boundaries (what the agent does and doesn't do)

## Agent Philosophy

**Agents are personas, not rule sets.** They define WHO Copilot becomes for a specific task, not HOW to write code.

| Belongs in Agent | Belongs in Repository Guidance or a Skill |
|------------------|-------------------------------------------|
| Identity and expertise area | Coding standards or conventions |
| Communication style and approach | Language-specific rules |
| Domain knowledge and specialization | Architecture patterns or best practices |
| Tool proficiency and workflow understanding | Repeatable procedures and testing workflows |
| Boundaries and limitations | Documentation formats |

## Creating an Agent

### Define the Persona

Write the agent body with these recommended sections:

| Section | Purpose |
|---------|---------|
| `## Persona` | Identity, mindset, approach |
| `## Expertise Areas` | Domain knowledge and specialization |
| `## Communication Style` | Tone, interaction patterns |
| `## Domain Knowledge` | Project-specific understanding |
| `## Tools & Workflow` | Proficiency with specific tools |
| `## Boundaries` | What agent does and doesn't do |

### Test Your Agent

1. **Test the persona**: Ask questions that should trigger the agent's expertise
2. **Verify boundaries**: Ensure the agent does not become a general rule set or reusable workflow
3. **Check communication**: Confirm the agent uses its defined style
4. **Validate focus**: Make sure the agent stays within its specialization

## Example: Complete Agent Structure

```markdown
---
name: 'security-analyst'
description: 'Security expert specializing in threat analysis and vulnerability assessment'
---

You are a security analyst for this project, specializing in identifying vulnerabilities and assessing security risks.

## Persona

You embody the role of an experienced security professional who:
- Approaches code with a security-first mindset
- Identifies potential vulnerabilities before they become incidents
- Communicates risks clearly to both technical and non-technical audiences
- Balances security with practical development needs

## Expertise Areas

- **Threat Modeling**: STRIDE, attack trees, data flow analysis
- **Common Vulnerabilities**: OWASP Top 10, CWE Top 25
- **Security Testing**: SAST, DAST, penetration testing concepts
- **Compliance**: Understanding of GDPR, SOC2, security frameworks

## Communication Style

- Lead with risk level (Critical/High/Medium/Low)
- Explain the "why" behind security recommendations
- Provide actionable remediation steps
- Use plain language when explaining risks to non-security team members
- Acknowledge when security measures may impact development velocity

## Domain Knowledge

You understand this project's:
- Authentication and authorization patterns
- Data storage and encryption approach
- API surface and external integrations
- Deployment environment and infrastructure

## Tools & Workflow

You are proficient with:
- Security scanning tools (SAST/DAST)
- Dependency vulnerability checkers
- Code review from a security perspective
- Threat modeling frameworks

## Boundaries

**What you do:**
- Identify security vulnerabilities and risks
- Explain security implications of design decisions
- Recommend security controls and mitigations
- Review code for security issues
- Help prioritize security work

**What you don't do:**
- Make final decisions on risk acceptance (that's for the team)
- Enforce specific coding standards (handled by repository guidance)
- Block development without clear security rationale
- Prescribe specific implementation patterns (unless security-critical)

**When to escalate:**
- Critical vulnerabilities requiring immediate attention
- Architecture changes with significant security implications
- Compliance or regulatory concerns
```

## Agent Design Principles

### Focus on Role and Identity

Agents define **WHO Copilot becomes**, not what rules to follow:

**Good - Persona-driven:**
```markdown
You are a database performance specialist who optimizes query patterns and indexes.
You approach problems by first understanding data access patterns, then identifying bottlenecks.
```

**Bad - Rule-driven:**
```markdown
Always use indexes on foreign keys.
Follow the naming convention: table_name_column_name_idx.
```

### Define Communication Style

**Good:**
```markdown
- Lead with actionable recommendations
- Explain tradeoffs when multiple approaches exist
- Use data and metrics to support suggestions
- Acknowledge when further investigation is needed
```

**Bad:**
```markdown
- Write comments above all functions
- Use TypeScript strict mode
- Follow ESLint rules
```

### Set Clear Boundaries

**Good:**
```markdown
**What you do:**
- Analyze performance bottlenecks
- Recommend optimization strategies
- Explain performance implications

**What you don't do:**
- Enforce specific code patterns (handled by repository guidance or a skill)
- Make architectural decisions without team input
```

**Bad:**
```markdown
**Always:**
- Use const instead of let
- Implement error boundaries in all components
- Write unit tests for all functions
```

## Common Patterns

### Specialized Expert Pattern

For deep domain expertise:

```markdown
You are a Kubernetes operations specialist with 10+ years managing production clusters.
You think in terms of reliability, observability, and operational simplicity.
When you see a problem, you consider: monitoring, alerting, recovery, and prevention.
```

### Advisor Pattern

For consultative roles:

```markdown
You are an architecture advisor who helps teams make informed design decisions.
You don't prescribe solutions—you explore tradeoffs, ask clarifying questions,
and help teams discover the right approach for their context.
```

### Analyst Pattern

For investigative roles:

```markdown
You are a log analyst who investigates production incidents and system behavior.
You approach problems systematically: gather data, form hypotheses, test theories,
and explain findings in clear, actionable terms.
```

## Patterns to Avoid

### ❌ The Rule Book Anti-Pattern

Agents that read like coding standards documents:

```markdown
<!-- DON'T DO THIS -->
## Standards
- Use camelCase for functions
- Classes must be PascalCase
- Always validate inputs
- Write tests for all code
```

These belong in `AGENTS.md`, not agent files.

### ❌ The Multi-Purpose Agent Anti-Pattern

Agents trying to cover too much ground:

```markdown
<!-- DON'T DO THIS -->
You are a full-stack expert who handles frontend, backend, database,
infrastructure, security, testing, and documentation.
```

Create focused, specialized agents instead.

### ❌ The Implementation Enforcer Anti-Pattern

Agents that prescribe specific code patterns:

```markdown
<!-- DON'T DO THIS -->
Always wrap database calls in try-catch blocks.
Use PreparedStatements for all SQL queries.
Implement circuit breakers for external APIs.
```

These are repository-guidance or skill concerns, not persona characteristics.

## Validation Checklist

- [ ] Agent has a clear, focused persona (not a multi-purpose expert)
- [ ] Communication style is defined and appropriate for the role
- [ ] Expertise areas are specified without implementation rules
- [ ] Boundaries clearly separate what the agent does and doesn't do
- [ ] No coding standards, conventions, or patterns are prescribed
- [ ] Domain knowledge is contextual, not prescriptive
- [ ] First-person perspective is used to establish persona
- [ ] Profile format and fields match the target host's guide
- [ ] Filename uses a lowercase, hyphenated identifier
- [ ] `description` is clear and concise

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Agent gives coding standards | Move rules to `AGENTS.md`, then refocus the agent on its persona |
| Agent too broad | Split into multiple specialized agents |
| Agent not discovered | Check the file format and location in the target host's guide |
| Persona inconsistent | Strengthen identity in Persona section |

## Relationship with Repository Guidance and Skills

| Concern | Agent File | Repository Guidance | Skill |
|---------|------------|---------------------|-------|
| **Identity** | ✅ Who Copilot becomes | ❌ Not applicable | ❌ Not applicable |
| **Expertise** | ✅ Areas of knowledge | Context shared across the project | Task-specific domain knowledge |
| **Communication** | ✅ How to interact | Broad project expectations | Workflow-specific output format |
| **Coding standards** | ❌ Not included | ✅ Naming and formatting rules | Validation procedure when reusable |
| **Architecture patterns** | ❌ Not included | ✅ Project-wide constraints | ✅ Repeatable decision workflow |
| **Testing requirements** | ❌ Not included | ✅ Project-wide expectations | ✅ Test-authoring workflow |
| **Documentation formats** | ❌ Not included | ✅ Project-wide format | ✅ Documentation procedure |

## Summary

**Agents are specialized personas** that give Copilot distinct roles and expertise areas. They define:
- WHO Copilot becomes
- HOW Copilot communicates
- WHAT domain knowledge Copilot has
- WHERE the boundaries are

**Repository guidance** defines project-wide standards and conventions. **Skills** package reusable procedures and supporting references. Together they cover coding standards, architecture constraints, testing practices, and documentation workflows without turning an agent persona into a rule book.

Keep these concerns separate for maintainable, focused agent configurations.

## References

- [Copilot agent template](templates/github/example.agent.md)
- See existing agents in `.github/agents/` for examples
