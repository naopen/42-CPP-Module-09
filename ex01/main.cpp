/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   main.cpp                                           :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: na-kannan <na-kannan@student.42.fr>        +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2025/01/01 12:00:00 by na-kannan          #+#    #+#             */
/*   Updated: 2025/01/01 12:00:00 by na-kannan         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include "RPN.hpp"

int main(int argc, char* argv[])
{
	// Check arguments
	if (argc != 2)
	{
		std::cerr << "Error" << std::endl;
		return 1;
	}
	
	// Create RPN calculator
	RPN calculator;
	
	try
	{
		// Calculate result
		int result = calculator.calculate(argv[1]);
		
		// Output result
		std::cout << result << std::endl;
	}
	catch (const std::exception& e)
	{
		std::cerr << "Error" << std::endl;
		return 1;
	}
	
	return 0;
}
