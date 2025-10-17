/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   PmergeMe.cpp                                       :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: na-kannan <na-kannan@student.42.fr>        +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2025/01/01 12:00:00 by na-kannan          #+#    #+#             */
/*   Updated: 2025/01/01 12:00:00 by na-kannan         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include "PmergeMe.hpp"

// Initialize static comparison counter
size_t PmergeMe::comparisonCount = 0;

// ========== Orthodox Canonical Form ==========

PmergeMe::PmergeMe()
{
	// Nothing to initialize
}

PmergeMe::PmergeMe(const PmergeMe& other)
{
	// Nothing to copy (no member variables)
	(void)other;
}

PmergeMe& PmergeMe::operator=(const PmergeMe& other)
{
	// Nothing to assign (no member variables)
	(void)other;
	return *this;
}

PmergeMe::~PmergeMe()
{
	// Nothing to destroy
}
