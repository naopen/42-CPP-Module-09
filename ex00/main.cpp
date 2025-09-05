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

#include "BitcoinExchange.hpp"

int main(int argc, char* argv[])
{
	// Check arguments
	if (argc != 2)
	{
		std::cerr << "Error: could not open file." << std::endl;
		return 1;
	}
	
	// Create BitcoinExchange instance
	BitcoinExchange btc;
	
	// Load database
	if (!btc.initialize("data.csv"))
	{
		std::cerr << "Error: could not load database." << std::endl;
		return 1;
	}
	
	// Process input file
	btc.processInputFile(argv[1]);
	
	return 0;
}
