/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   RPN.hpp                                            :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: na-kannan <na-kannan@student.42.fr>        +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2025/01/01 12:00:00 by na-kannan          #+#    #+#             */
/*   Updated: 2025/01/01 12:00:00 by na-kannan         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#ifndef RPN_HPP
# define RPN_HPP

# include <iostream>
# include <sstream>
# include <string>
# include <stack>
# include <cstdlib>

class RPN
{
private:
	// std::stackを選択した理由：
	// 1. 逆ポーランド記法は後入れ先出し（LIFO）の性質を持つ
	// 2. push/popが O(1) で高速
	// 3. RPN計算アルゴリズムに最適なデータ構造
	// Note: Ex00で使用したstd::mapは使用禁止
	std::stack<int>	_stack;
	
	// Private helper methods
	bool	_isOperator(const std::string& token) const;
	bool	_isNumber(const std::string& token) const;
	int		_performOperation(int a, int b, char op) const;
	void	_clearStack();
	
public:
	// Orthodox Canonical Form
	RPN();								// Default constructor
	RPN(const RPN& src);				// Copy constructor
	RPN& operator=(const RPN& rhs);	// Assignment operator
	~RPN();								// Destructor
	
	// Public methods
	int		calculate(const std::string& expression);
};

#endif // RPN_HPP
