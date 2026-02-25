#!/bin/bash

# Gemini CLI Development Helper Script
# Usage: ./gemini-dev.sh <prompt_name> "<your_input>"

# Configuration
CONFIG_FILE=".gemini/config.yaml"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}=== $1 ===${NC}"
}

# Function to check if Gemini CLI is installed
check_gemini_cli() {
    if ! command -v gemini &> /dev/null; then
        print_error "Gemini CLI is not installed."
        echo "Please install it using:"
        echo "  pip install google-generativeai"
        echo "  # or"
        echo "  npm install -g @google/generative-ai"
        exit 1
    fi
}

# Function to check if API key is set
check_api_key() {
    if [[ -z "${GEMINI_API_KEY}" ]]; then
        print_error "GEMINI_API_KEY environment variable is not set."
        echo "Please set it using:"
        echo "  export GEMINI_API_KEY=\"your-api-key-here\""
        exit 1
    fi
}

# Function to check if config file exists
check_config() {
    if [[ ! -f "$PROJECT_ROOT/$CONFIG_FILE" ]]; then
        print_error "Configuration file not found: $CONFIG_FILE"
        echo "Please make sure you're running this script from the project root directory."
        exit 1
    fi
}

# Function to list available prompts
list_prompts() {
    print_header "Available Prompts"
    echo "implementation     - Implementation tasks with TDD"
    echo "test_guide         - Test code writing guidance"
    echo "software_architect - Architecture design"
    echo "task_breakdown     - Project task breakdown"
    echo "problem_analysis   - Requirements analysis"
    echo "research           - Technical research"
    echo ""
    echo "Usage: $0 <prompt_name> \"<your_input>\""
    echo "Example: $0 implementation \"Create a Django user model\""
}

# Function to run Gemini with specified prompt
run_gemini() {
    local prompt_name="$1"
    local input_text="$2"
    
    print_header "Running Gemini CLI"
    print_status "Prompt: $prompt_name"
    print_status "Input: $input_text"
    echo ""
    
    cd "$PROJECT_ROOT" || exit 1
    gemini --config "$CONFIG_FILE" --prompt "$prompt_name" "$input_text"
}

# Main script logic
main() {
    # Check prerequisites
    check_gemini_cli
    check_api_key
    check_config
    
    # Parse arguments
    if [[ $# -eq 0 ]]; then
        list_prompts
        exit 0
    fi
    
    if [[ $# -lt 2 ]]; then
        print_error "Insufficient arguments provided."
        echo ""
        list_prompts
        exit 1
    fi
    
    local prompt_name="$1"
    local input_text="$2"
    
    # Validate prompt name
    case "$prompt_name" in
        implementation|test_guide|software_architect|task_breakdown|problem_analysis|research)
            run_gemini "$prompt_name" "$input_text"
            ;;
        *)
            print_error "Invalid prompt name: $prompt_name"
            echo ""
            list_prompts
            exit 1
            ;;
    esac
}

# Run main function with all arguments
main "$@" 