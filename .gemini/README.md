# Gemini CLI Configuration for Software Development

This directory contains Gemini CLI configuration and prompt templates for software development tasks, converted from Claude agent specifications.

## Directory Structure

```
.gemini/
├── config.yaml              # Main configuration file
├── prompts/                 # Prompt templates directory
│   ├── implementation.md    # Implementation tasks
│   ├── test_guide.md       # Test code writing
│   ├── software_architect.md # Architecture design
│   ├── task_breakdown.md   # Task breakdown
│   ├── problem_analysis.md # Requirements analysis
│   └── research.md         # Research tasks
└── README.md               # This file
```

## Setup

1. **Install Gemini CLI** (if not already installed):
   ```bash
   pip install google-generativeai
   # or
   npm install -g @google/generative-ai
   ```

2. **Set up API Key**:
   ```bash
   export GEMINI_API_KEY="your-api-key-here"
   ```

3. **Configure Gemini CLI** to use this configuration:
   ```bash
   gemini --config .gemini/config.yaml
   ```

## Usage

### Basic Usage

```bash
# Use a specific prompt template
gemini --config .gemini/config.yaml --prompt implementation "Create a Django user authentication system"

# Use the test guide prompt
gemini --config .gemini/config.yaml --prompt test_guide "Write tests for a user registration function"

# Use the architecture prompt
gemini --config .gemini/config.yaml --prompt software_architect "Design a microservices architecture for an e-commerce platform"
```

### Available Prompts

| Prompt Name | Description | Use Case |
|-------------|-------------|----------|
| `implementation` | Implementation tasks with TDD | Code implementation, feature development |
| `test_guide` | Test code writing guidance | Writing unit tests, TDD, test strategies |
| `software_architect` | Architecture design | System design, technology selection |
| `task_breakdown` | Project task breakdown | Project planning, task organization |
| `problem_analysis` | Requirements analysis | Requirements gathering, problem definition |
| `research` | Technical research | Technology evaluation, best practices |

### Examples

#### 1. Implementation Task
```bash
gemini --config .gemini/config.yaml --prompt implementation \
  "Implement a REST API for user management with Django REST Framework. 
   Include user registration, login, profile management, and proper authentication."
```

#### 2. Test Code Writing
```bash
gemini --config .gemini/config.yaml --prompt test_guide \
  "Write comprehensive tests for a Django model that handles user profiles 
   with fields: username, email, first_name, last_name, created_at, updated_at."
```

#### 3. Architecture Design
```bash
gemini --config .gemini/config.yaml --prompt software_architect \
  "Design the architecture for a real-time chat application that supports 
   multiple rooms, user authentication, message history, and file sharing."
```

#### 4. Task Breakdown
```bash
gemini --config .gemini/config.yaml --prompt task_breakdown \
  "Break down the development of a blog platform with user authentication, 
   post creation/editing, comments, and admin panel into implementable tasks."
```

#### 5. Problem Analysis
```bash
gemini --config .gemini/config.yaml --prompt problem_analysis \
  "Analyze the requirements for building a project management tool for 
   small teams with task tracking, time logging, and basic reporting."
```

#### 6. Research
```bash
gemini --config .gemini/config.yaml --prompt research \
  "Research the best Python web frameworks for building RESTful APIs, 
   comparing Django REST Framework, FastAPI, and Flask-RESTful."
```

## Configuration Customization

### Modifying Model Parameters

Edit `.gemini/config.yaml` to adjust model behavior:

```yaml
# API Configuration
model: "gemini-pro"
temperature: 0.7        # Creativity level (0.0-1.0)
max_tokens: 4096       # Maximum response length
top_p: 0.8             # Nucleus sampling
top_k: 40              # Top-k sampling
```

### Adding Custom Prompts

1. Create a new prompt file in `.gemini/prompts/`:
   ```bash
   touch .gemini/prompts/my_custom_prompt.md
   ```

2. Add the prompt to `config.yaml`:
   ```yaml
   prompts:
     my_custom: ".gemini/prompts/my_custom_prompt.md"
   ```

3. Use the custom prompt:
   ```bash
   gemini --config .gemini/config.yaml --prompt my_custom "Your input here"
   ```

## Best Practices

1. **Use Specific Prompts**: Choose the most appropriate prompt for your task
2. **Provide Context**: Include relevant background information in your input
3. **Iterate**: Use the output as a starting point and refine as needed
4. **Combine Prompts**: Use different prompts for different phases of development
5. **Follow TDD**: Most prompts emphasize test-driven development

## Troubleshooting

### Common Issues

1. **API Key Not Set**:
   ```bash
   export GEMINI_API_KEY="your-api-key-here"
   ```

2. **Configuration File Not Found**:
   ```bash
   # Make sure you're in the project root directory
   ls -la .gemini/config.yaml
   ```

3. **Prompt Not Found**:
   ```bash
   # Check available prompts in config.yaml
   grep -A 20 "prompts:" .gemini/config.yaml
   ```

## Contributing

To add new prompts or improve existing ones:

1. Create or modify prompt files in `.gemini/prompts/`
2. Update `config.yaml` if adding new prompts
3. Test the prompts with various inputs
4. Update this README with usage examples

## License

This configuration is based on Claude agent specifications and is provided for educational and development purposes. 