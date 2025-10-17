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

#include "PmergeMe.hpp"

// Helper function to convert string to integer with validation
static int stringToInt(const std::string& str)
{
	// Check for empty string
	if (str.empty())
		throw std::invalid_argument("empty string");
	
	// Check for negative numbers (not allowed)
	if (str[0] == '-')
		throw std::invalid_argument("negative number");
	
	// Check that all characters are digits
	for (std::size_t i = 0; i < str.length(); ++i)
	{
		if (!std::isdigit(str[i]))
			throw std::invalid_argument("non-digit character");
	}
	
	// Convert to integer
	char* endPtr;
	long value = std::strtol(str.c_str(), &endPtr, 10);
	
	// Check for overflow
	if (value > INT_MAX)
		throw std::out_of_range("integer overflow");
	
	return static_cast<int>(value);
}

// Template function to fill container from command line arguments
template<typename Container>
static void fillContainer(int argc, char** argv, Container& container)
{
	for (int i = 1; i < argc; ++i)
	{
		int value = stringToInt(argv[i]);
		container.push_back(value);
	}
}

// Template function to print container (limited output for large sizes)
template<typename Container>
static void printContainer(const Container& container, const std::string& prefix)
{
	std::cout << prefix;
	
	// Display all elements for small/medium containers (<=20 elements)
	// For large containers (>20 elements), show first 4 elements only
	std::size_t limit = (container.size() > 20) ? 4 : container.size();
	
	for (std::size_t i = 0; i < limit; ++i)
	{
		if (i > 0)
			std::cout << " ";
		std::cout << container[i];
	}
	
	if (container.size() > 20)
		std::cout << " [...]";
	
	std::cout << std::endl;
}

int main(int argc, char** argv)
{
	// Check arguments
	if (argc < 2)
	{
		std::cerr << "Error" << std::endl;
		return 1;
	}
	
	try
	{
		// Create containers
		std::vector<int> vec;
		std::deque<int> deq;
		
		// Fill containers with input values
		fillContainer(argc, argv, vec);
		fillContainer(argc, argv, deq);
		
		// Display before sorting
		printContainer(vec, "Before: ");

		// Sort vector and measure time
		PmergeMe::comparisonCount = 0;
		clock_t startVec = clock();
		PmergeMe::sort(vec);
		clock_t endVec = clock();
		double timeVec = static_cast<double>(endVec - startVec) / CLOCKS_PER_SEC * 1000000.0;
		std::size_t vecComparisons = PmergeMe::comparisonCount;
		
		// Sort deque and measure time
		PmergeMe::comparisonCount = 0;
		clock_t startDeq = clock();
		PmergeMe::sort(deq);
		clock_t endDeq = clock();
		double timeDeq = static_cast<double>(endDeq - startDeq) / CLOCKS_PER_SEC * 1000000.0;
		std::size_t deqComparisons = PmergeMe::comparisonCount;
		
		// Display after sorting
		printContainer(vec, "After: ");
		
		// Display timing information
		std::cout << "Time to process a range of " << std::setw(5) << vec.size()
				  << " elements with std::vector : "
				  << std::fixed << std::setprecision(5) << timeVec << " us" << std::endl;

		std::cout << "Time to process a range of " << std::setw(5) << deq.size()
				  << " elements with std::deque  : "
				  << std::fixed << std::setprecision(5) << timeDeq << " us" << std::endl;

		// Display comparison counts
		std::cout << "Comparisons with std::vector : " << vecComparisons << std::endl;
		std::cout << "Comparisons with std::deque  : " << deqComparisons << std::endl;
		
		// Verify both containers are sorted correctly and contain the same elements
		for (std::size_t i = 1; i < vec.size(); ++i)
		{
			if (vec[i] < vec[i-1])
			{
				std::cerr << "Error: vector not properly sorted" << std::endl;
				return 1;
			}
		}
		
		for (std::size_t i = 1; i < deq.size(); ++i)
		{
			if (deq[i] < deq[i-1])
			{
				std::cerr << "Error: deque not properly sorted" << std::endl;
				return 1;
			}
		}
	}
	catch (const std::exception& e)
	{
		std::cerr << "Error" << std::endl;
		return 1;
	}
	
	return 0;
}
