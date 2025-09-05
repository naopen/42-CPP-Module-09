/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   BitcoinExchange.cpp                                :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: na-kannan <na-kannan@student.42.fr>        +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2025/01/01 12:00:00 by na-kannan          #+#    #+#             */
/*   Updated: 2025/01/01 12:00:00 by na-kannan         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include "BitcoinExchange.hpp"

// ========== Orthodox Canonical Form ==========

BitcoinExchange::BitcoinExchange() {}

BitcoinExchange::BitcoinExchange(const BitcoinExchange& src) : _database(src._database) {}

BitcoinExchange& BitcoinExchange::operator=(const BitcoinExchange& rhs)
{
	if (this != &rhs)
	{
		_database = rhs._database;
	}
	return *this;
}

BitcoinExchange::~BitcoinExchange() {}

// ========== Private Helper Methods ==========

bool BitcoinExchange::_loadDatabase(const std::string& filename)
{
	std::ifstream file(filename.c_str());
	if (!file.is_open())
	{
		std::cerr << "Error: could not open database file." << std::endl;
		return false;
	}
	
	std::string line;
	// Skip header line
	if (!std::getline(file, line))
	{
		std::cerr << "Error: database file is empty." << std::endl;
		return false;
	}
	
	while (std::getline(file, line))
	{
		std::size_t commaPos = line.find(',');
		if (commaPos == std::string::npos)
			continue;
		
		std::string date = line.substr(0, commaPos);
		std::string rateStr = line.substr(commaPos + 1);
		
		try
		{
			float rate = _stringToFloat(rateStr);
			_database[date] = rate;
		}
		catch (...)
		{
			// Skip invalid lines in database
			continue;
		}
	}
	
	file.close();
	return !_database.empty();
}

bool BitcoinExchange::_isLeapYear(int year) const
{
	return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
}

bool BitcoinExchange::_isValidDate(const std::string& date) const
{
	// Format: YYYY-MM-DD
	if (date.length() != 10)
		return false;
	
	if (date[4] != '-' || date[7] != '-')
		return false;
	
	// Check if all digits are valid
	for (int i = 0; i < 10; ++i)
	{
		if (i == 4 || i == 7)
			continue;
		if (!std::isdigit(date[i]))
			return false;
	}
	
	// Parse year, month, day
	int year = std::atoi(date.substr(0, 4).c_str());
	int month = std::atoi(date.substr(5, 2).c_str());
	int day = std::atoi(date.substr(8, 2).c_str());
	
	// Validate year (Bitcoin started in 2009)
	if (year < 2009 || year > 2030)
		return false;
	
	// Validate month
	if (month < 1 || month > 12)
		return false;
	
	// Days per month
	int daysInMonth[] = {0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};
	
	// Adjust for leap year
	if (_isLeapYear(year))
		daysInMonth[2] = 29;
	
	// Validate day
	if (day < 1 || day > daysInMonth[month])
		return false;
	
	return true;
}

float BitcoinExchange::_stringToFloat(const std::string& str) const
{
	char* endPtr;
	errno = 0;
	
	double value = std::strtod(str.c_str(), &endPtr);
	
	// Check for conversion errors
	if (errno == ERANGE || value > std::numeric_limits<float>::max() || 
		value < -std::numeric_limits<float>::max())
	{
		throw std::runtime_error("number out of range");
	}
	
	// Check if entire string was converted
	if (*endPtr != '\0')
	{
		// Allow trailing spaces
		while (*endPtr)
		{
			if (!std::isspace(*endPtr))
				throw std::runtime_error("invalid number format");
			endPtr++;
		}
	}
	
	return static_cast<float>(value);
}

std::string BitcoinExchange::_trim(const std::string& str) const
{
	std::size_t first = str.find_first_not_of(" \t\n\r");
	if (first == std::string::npos)
		return "";
	
	std::size_t last = str.find_last_not_of(" \t\n\r");
	return str.substr(first, last - first + 1);
}

// ========== Public Methods ==========

bool BitcoinExchange::initialize(const std::string& databaseFile)
{
	return _loadDatabase(databaseFile);
}

void BitcoinExchange::processInputFile(const std::string& inputFile)
{
	std::ifstream file(inputFile.c_str());
	if (!file.is_open())
	{
		std::cerr << "Error: could not open file." << std::endl;
		return;
	}
	
	std::string line;
	bool isFirstLine = true;
	
	while (std::getline(file, line))
	{
		// Skip header line if it exists
		if (isFirstLine)
		{
			isFirstLine = false;
			if (line == "date | value" || line == "date|value")
				continue;
		}
		
		// Find the pipe separator
		std::size_t pipePos = line.find('|');
		if (pipePos == std::string::npos)
		{
			std::cerr << "Error: bad input => " << line << std::endl;
			continue;
		}
		
		// Extract date and value
		std::string dateStr = _trim(line.substr(0, pipePos));
		std::string valueStr = _trim(line.substr(pipePos + 1));
		
		// Validate date
		if (!_isValidDate(dateStr))
		{
			std::cerr << "Error: bad input => " << dateStr << std::endl;
			continue;
		}
		
		// Parse and validate value
		float value;
		try
		{
			value = _stringToFloat(valueStr);
		}
		catch (...)
		{
			std::cerr << "Error: bad input => " << line << std::endl;
			continue;
		}
		
		// Check value range
		if (value < 0)
		{
			std::cerr << "Error: not a positive number." << std::endl;
			continue;
		}
		
		if (value > 1000)
		{
			std::cerr << "Error: too large a number." << std::endl;
			continue;
		}
		
		// Get exchange rate and calculate result
		float rate = getExchangeRate(dateStr);
		float result = value * rate;
		
		// Output result
		std::cout << dateStr << " => " << value << " = " << result << std::endl;
	}
	
	file.close();
}

float BitcoinExchange::getExchangeRate(const std::string& date) const
{
	// Find exact date or the closest previous date
	std::map<std::string, float>::const_iterator it = _database.find(date);
	
	if (it != _database.end())
	{
		// Exact date found
		return it->second;
	}
	
	// Use lower_bound to find the first date greater than the target
	it = _database.lower_bound(date);
	
	if (it == _database.begin())
	{
		// No earlier date exists, use the first available rate
		return it->second;
	}
	
	// Move to the previous date (the closest date before the target)
	--it;
	return it->second;
}
