#include <sys/wait.h>
#include <linux/limits.h>
#include <unistd.h>
#include <cstring>
#include <iostream>
#include "floorcfg.hpp"
#include "lexer.hpp"

bool ValidateConfig(FloorCfg::Config &config, const std::string &cfgpath)
{
	if (!config.KeyExists("shell:prompt"))
	{
		std::cerr << cfgpath << ": Missing 'shell:prompt'" << std::endl;
		return false;
	}

	if (!config.KeyIsOfType("shell:prompt", FloorCfg::Value::Type::String))
	{
		std::cerr << cfgpath << ": Value of 'shell:prompt' must be a string" << std::endl;
		return false;
	}

	return true;
}

constexpr std::string_view Trim(const std::string_view sv, const std::string &charset) noexcept
{
	const auto first = sv.find_first_not_of(charset);
	if (first == std::string_view::npos)
		return {};
	const auto last = sv.find_last_not_of(charset);
	return sv.substr(first, last - first + 1);
}

void ReplaceAll(std::string &str, const std::string_view from, const std::string_view to)
{
	if (from.empty())
		return;
	std::size_t i = 0;
	while ((i = str.find(from, i)) != std::string::npos)
	{
		str.replace(i, from.length(), to);
		i += to.length();
	}
}

bool Dispatch(const std::string &opcode, const std::vector<std::string> &operands)
{
	if (opcode == "exit")
		return false;

	if (opcode == "cd")
	{
		if (operands.size() < 1)
		{
			std::cerr << "cd: missing 'directory' operand" << std::endl;
			return true;
		}

		if (operands.size() > 1)
		{
			std::cerr << "cd: too many passed operands" << std::endl;
			return true;
		}

		if (chdir(operands.front().c_str()) != 0)
		{
			std::perror("cd");
			return true;
		}

		return true;
	}

	if (access(opcode.c_str(), F_OK) == 0)
	{
		pid_t pid = fork();
		if (pid < 0)
		{
			std::perror("fork");
			return true;
		}
		else if (pid == 0)
		{
			auto argv = (const char **)std::malloc(sizeof(char *) * (operands.size() + 1));
			for (std::size_t i = 0; i < operands.size(); i++)
				argv[i + 1] = operands.at(i).c_str();
			argv[0] = opcode.c_str();

			int status = execv(opcode.c_str(), (char *const *)argv);
			std::free((void *)argv);
			_exit(status);
		}

		waitpid(pid, nullptr, 0);
		return true;
	}

	std::cerr << "Unknown opcode '" << opcode << '\'' << std::endl;
	std::perror("\tDispatch");
	return true;
}

bool Prompt(Lexer &lexer, const std::string &prompt)
{
	char cwd[PATH_MAX];
	getcwd(cwd, PATH_MAX);

	char host[_SC_HOST_NAME_MAX];
	gethostname(host, _SC_HOST_NAME_MAX);

	std::string pprompt = prompt;
	ReplaceAll(pprompt, "{cwd}", cwd);
	ReplaceAll(pprompt, "{user}", getlogin());
	ReplaceAll(pprompt, "{host}", host);
	std::cout << pprompt;

	std::string input;
	if (!std::getline(std::cin, input))
		return false;
	std::string_view line = Trim(input, " \t");
	if (line.empty())
		return true;

	std::vector<token_t> tokens = lexer.Tokenize(line);
	if (tokens.empty())
	{
		std::cerr << lexer.col << ": " << lexer.error << std::endl;
		return true;
	}

	std::string opcode;
	std::vector<std::string> operands;
	for (const token_t &token : tokens)
	{
		if (token.type == TokenType::End)
			break;
		else if (token.type == TokenType::Opcode)
			opcode = token.value;
		else if (token.type == TokenType::Operand)
			operands.push_back(token.value);
		else
		{
			std::cerr << "How the fuck did you manage to produce an invalid token type??" << std::endl;
			return true;
		}
	}

	if (opcode.empty())
	{
		std::cerr << "How the fuck did you manage to not present an opcode??" << std::endl;
		return true;
	}

	return Dispatch(opcode, operands);
}

int main()
{
	std::string cfgpath = "/etc/shell.cfg";
	std::ifstream cfgfile(cfgpath);
	if (!cfgfile)
	{
		std::cerr << "Failed to open " << cfgpath << std::endl;
		std::perror("\tifstream");
		return EXIT_FAILURE;
	}

	FloorCfg::Config config;
	if (!config.LoadFile(cfgfile, std::cerr))
		return EXIT_FAILURE;

	if (!ValidateConfig(config, cfgpath))
		return EXIT_FAILURE;

	std::string prompt = config.GetString("shell:prompt");
	Lexer lexer;
	while (Prompt(lexer, prompt))
		;
	return EXIT_SUCCESS;
}
