/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   PmergeMe.tpp                                       :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: na-kannan <na-kannan@student.42.fr>        +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2025/01/01 12:00:00 by na-kannan          #+#    #+#             */
/*   Updated: 2025/01/01 12:00:00 by na-kannan         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#ifndef PMERGEME_TPP
# define PMERGEME_TPP

// Binary insertion with limited search range
template<typename T, typename Compare>
void PmergeMe::binaryInsertion(std::vector<T>& v, std::size_t endIndex,
                               const T& value, Compare comp)
{
	// Manual binary search to count comparisons
	std::size_t left = 0;
	std::size_t right = endIndex;

	while (left < right)
	{
		std::size_t mid = left + (right - left) / 2;
		++comparisonCount;
		if (comp(v[mid], value))
			left = mid + 1;
		else
			right = mid;
	}

	v.insert(v.begin() + left, value);
}

// Jacobsthal-based insertion order
// J(0) = 0, J(1) = 1, J(n) = J(n-1) + 2 * J(n-2)
// Sequence: {0, 1, 1, 3, 5, 11, 21, 43, ...}
template<typename Iterator>
void PmergeMe::insertion(std::vector<GroupIterator<Iterator> >& sortedGroups,
                        std::vector<GroupIterator<Iterator> >& toBeInserted)
{
	std::size_t binarySearchEndIndex = 0;
	
	// Insert first element
	sortedGroups.insert(sortedGroups.begin(), toBeInserted[0]);
	binarySearchEndIndex = std::min(binarySearchEndIndex + 2, sortedGroups.size());
	
	if (toBeInserted.size() < 2)
		return;
	
	// Insert second element (special case with limited positions)
	++comparisonCount;
	if (*toBeInserted[1] < *sortedGroups[0])
		sortedGroups.insert(sortedGroups.begin(), toBeInserted[1]);
	else
	{
		++comparisonCount;
		if (*toBeInserted[1] < *sortedGroups[1])
			sortedGroups.insert(sortedGroups.begin() + 1, toBeInserted[1]);
		else
			sortedGroups.insert(sortedGroups.begin() + 2, toBeInserted[1]);
	}
	binarySearchEndIndex = std::min(binarySearchEndIndex + 2, sortedGroups.size());
	
	// Jacobsthal-based insertion for remaining elements
	std::size_t prevSeq = 1;
	std::size_t currentSeq = 3;
	
	while (true)
	{
		const std::size_t startIndex = std::min(currentSeq, toBeInserted.size() - 1);
		binarySearchEndIndex = std::min(binarySearchEndIndex + 2 * prevSeq, sortedGroups.size());
		
		// Insert in reverse order from startIndex to prevSeq
		for (std::size_t i = startIndex; i > prevSeq; --i)
		{
			binaryInsertion(sortedGroups, binarySearchEndIndex, 
						   toBeInserted[i], GroupIterator<Iterator>::compare);
		}
		
		if (startIndex == toBeInserted.size() - 1)
			break;
		
		// Next Jacobsthal number
		const std::size_t nextSeq = currentSeq + 2 * prevSeq;
		prevSeq = currentSeq;
		currentSeq = nextSeq;
	}
}

// Main Ford-Johnson algorithm implementation
template<typename Iterator>
void PmergeMe::mergeInsertionSort(GroupIterator<Iterator> begin,
                                  GroupIterator<Iterator> end)
{
	typename GroupIterator<Iterator>::difference_type size = std::distance(begin, end);
	if (size < 2)
		return;
	
	bool hasUnpairedGroup = (size % 2 == 1);
	
	// Step 1: Compare and swap pairs
	GroupIterator<Iterator> pairEnd = hasUnpairedGroup ? end - 1 : end;
	for (GroupIterator<Iterator> it = begin; it != pairEnd; it += 2)
	{
		// Ensure larger element is second in each pair
		++comparisonCount;
		if (GroupIterator<Iterator>::compare(it + 1, it))
			it.iter_swap(it + 1);
	}
	
	// Step 2: Recursively sort pairs (double group size)
	mergeInsertionSort(GroupIterator<Iterator>(begin, 2), 
					  GroupIterator<Iterator>(pairEnd, 2));
	
	// Step 3: Split into main chain (larger elements) and pending chain (smaller elements)
	std::vector<GroupIterator<Iterator> > sortedGroups;  // Main chain
	std::vector<GroupIterator<Iterator> > toBeInserted;  // Pending chain
	
	for (GroupIterator<Iterator> it = begin; it != pairEnd; it += 2)
	{
		toBeInserted.push_back(it);      // Smaller element
		sortedGroups.push_back(it + 1);  // Larger element
	}
	
	if (hasUnpairedGroup)
		toBeInserted.push_back(pairEnd); // Add unpaired element
	
	// Step 4: Insert pending elements using Jacobsthal sequence
	insertion(sortedGroups, toBeInserted);
	
	// Step 5: Copy sorted result back to original container
	std::vector<typename GroupIterator<Iterator>::value_type> tmp;
	for (typename std::vector<GroupIterator<Iterator> >::iterator it = sortedGroups.begin();
		 it != sortedGroups.end(); ++it)
	{
		for (typename GroupIterator<Iterator>::difference_type i = 0; 
			 i < it->getGroupSize(); ++i)
		{
			tmp.push_back(*(it->base() + i));
		}
	}
	std::copy(tmp.begin(), tmp.end(), begin.base());
}

#endif // PMERGEME_TPP
