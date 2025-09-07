/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   BitcoinExchange.hpp                                :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: na-kannan <na-kannan@student.42.fr>        +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2025/01/01 12:00:00 by na-kannan          #+#    #+#             */
/*   Updated: 2025/01/01 12:00:00 by na-kannan         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#ifndef BITCOINEXCHANGE_HPP
# define BITCOINEXCHANGE_HPP

# include <iostream>
# include <fstream>
# include <sstream>
# include <string>
# include <map>
# include <algorithm>
# include <cstdlib>
# include <climits>
# include <cerrno>
# include <limits>

class BitcoinExchange
{
private:
	// std::mapを選択した理由：
	// 1. キー（日付）による効率的な検索 O(log n)
	// 2. 自動的にソートされる（日付順の処理に最適）
	// 3. lower_bound()で「最も近い過去の日付」を効率的に検索可能
	std::map<std::string, float>	_database;
	
	// Private helper methods
	bool			_loadDatabase(const std::string& filename);
	bool			_isValidDate(const std::string& date) const;
	bool			_isLeapYear(int year) const;
	float			_stringToFloat(const std::string& str) const;
	std::string		_trim(const std::string& str) const;
	
public:
	// Orthodox Canonical Form
	BitcoinExchange();										// Default constructor
	BitcoinExchange(const BitcoinExchange& src);			// Copy constructor
	BitcoinExchange& operator=(const BitcoinExchange& rhs);// Assignment operator
	~BitcoinExchange();										// Destructor
	
	// Public methods
	bool	initialize(const std::string& databaseFile);
	void	processInputFile(const std::string& inputFile);
	float	getExchangeRate(const std::string& date) const;
};

#endif // BITCOINEXCHANGE_HPP
