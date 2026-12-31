#include "lexer.hpp"

std::vector<token_t> Lexer::Tokenize(const std::string_view &line)
{
	col = 1;
	tokens.clear();
	in_string = false;

	for (unsigned int i = 0; i < line.length(); i++, col++)
	{
		char c = line.at(i);

		if (in_string)
		{
			if (c == '"')
			{
				in_string = false;
				if (!FlushTemp())
					return {};
				continue;
			}

			temp.push_back(c);
			continue;
		}

		if (c == '#')
		{
			if (!FlushTemp())
				return {};
			break;
		}

		if (c == ' ' || c == '\t')
		{
			if (!FlushTemp())
				return {};
			continue;
		}

		if (c == '"')
		{
			if (!FlushTemp())
				return {};
			in_string = true;
			continue;
		}

		temp.push_back(c);
	}

	if (!FlushTemp())
		return {};
	tokens.push_back(token_t{TokenType::End, std::string(), col});
	return tokens;
}

bool Lexer::FlushTemp()
{
	if (!temp.empty())
	{
		if (in_string)
		{
			error = "unterminated string";
			return false;
		}

		tokens.push_back(token_t{tokens.empty() ? TokenType::Opcode : TokenType::Operand, std::string(temp), col});
		temp.clear();
	}

	return true;
}
