/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   RPN.cpp                                            :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: na-kannan <na-kannan@student.42.fr>        +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2025/01/01 12:00:00 by na-kannan          #+#    #+#             */
/*   Updated: 2025/01/01 12:00:00 by na-kannan         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include "RPN.hpp"

// ========== Orthodox Canonical Form ==========

RPN::RPN() {}

RPN::RPN(const RPN& src) : _stack(src._stack) {}

RPN& RPN::operator=(const RPN& rhs)
{
	if (this != &rhs)
	{
		_stack = rhs._stack;
	}
	return *this;
}

RPN::~RPN() {}

// ========== Private Helper Methods ==========

bool RPN::_isOperator(const std::string& token) const
{
	return (token.length() == 1 && 
			(token[0] == '+' || token[0] == '-' || 
			 token[0] == '*' || token[0] == '/'));
}

bool RPN::_isNumber(const std::string& token) const
{
	if (token.empty())
		return false;
	
	// Handle negative numbers
	std::size_t start = 0;
	if (token[0] == '-' && token.length() > 1)
		start = 1;
	
	// Check if all remaining characters are digits
	for (std::size_t i = start; i < token.length(); ++i)
	{
		if (!std::isdigit(token[i]))
			return false;
	}
	
	// Check if number is less than 10
	int value = std::atoi(token.c_str());
	if (value >= 10 || value < 0)
		return false;
	
	return true;
}

int RPN::_performOperation(int a, int b, char op) const
{
	switch (op)
	{
		case '+':
			return a + b;
		case '-':
			return a - b;
		case '*':
			return a * b;
		case '/':
			if (b == 0)
				throw std::runtime_error("Error: division by zero");
			return a / b;
		default:
			throw std::runtime_error("Error: invalid operator");
	}
}

void RPN::_clearStack()
{
	while (!_stack.empty())
		_stack.pop();
}

// ========== Public Methods ==========

int RPN::calculate(const std::string& expression)
{
	// Clear stack before calculation
	_clearStack();
	
	// Parse the expression
	std::istringstream iss(expression);
	std::string token;
	
	while (iss >> token)
	{
		if (_isNumber(token))
		{
			// Push number onto stack
			_stack.push(std::atoi(token.c_str()));
		}
		else if (_isOperator(token))
		{
			// Check if we have at least 2 operands
			if (_stack.size() < 2)
				throw std::runtime_error("Error: insufficient operands");
			
			// Pop two operands (note the order!)
			int b = _stack.top();
			_stack.pop();
			int a = _stack.top();
			_stack.pop();
			
			// Perform operation and push result
			int result = _performOperation(a, b, token[0]);
			_stack.push(result);
		}
		else
		{
			throw std::runtime_error("Error: invalid token");
		}
	}
	
	// Check final stack state
	if (_stack.size() != 1)
		throw std::runtime_error("Error: invalid expression");
	
	return _stack.top();
}
