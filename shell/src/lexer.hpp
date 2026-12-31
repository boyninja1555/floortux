#pragma once

#include <vector>
#include <string>

enum class TokenType
{
	End,
	Opcode,
	Operand,
};

struct token_t
{
	TokenType type;
	std::string value;
	unsigned int col;
};

class Lexer
{
public:
	unsigned int col;
	std::string error;

	std::vector<token_t> Tokenize(const std::string_view &line);

private:
	std::vector<token_t> tokens;

	bool in_string;
	std::string temp;

	bool FlushTemp();
};
