/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   PmergeMe.hpp                                       :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: na-kannan <na-kannan@student.42.fr>        +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2025/01/01 12:00:00 by na-kannan          #+#    #+#             */
/*   Updated: 2025/01/01 12:00:00 by na-kannan         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#ifndef PMERGEME_HPP
# define PMERGEME_HPP

# include <iostream>
# include <iomanip>
# include <sstream>
# include <vector>
# include <deque>
# include <algorithm>
# include <ctime>
# include <cstdlib>
# include <climits>

// コンテナ選択の理由：
// std::vector - 連続メモリ配置により、キャッシュ効率が高く、ランダムアクセスが高速
// std::deque - 両端への挿入が効率的で、メモリ再配置が少ない
// Note: Ex00のstd::map、Ex01のstd::stackは使用禁止

class PmergeMe
{
public:
	static size_t comparisonCount;

private:
	// GroupIteratorテンプレートクラス
	// Ford-Johnsonアルゴリズムの核心：要素をグループとして扱う
	template<typename Iterator>
	class GroupIterator
	{
	public:
		typedef typename std::iterator_traits<Iterator>::difference_type difference_type;
		typedef typename std::iterator_traits<Iterator>::value_type value_type;
		typedef typename std::iterator_traits<Iterator>::pointer pointer;
		typedef typename std::iterator_traits<Iterator>::reference reference;
		typedef typename std::iterator_traits<Iterator>::iterator_category iterator_category;
		typedef Iterator iterator_type;

		GroupIterator() : _it(), _groupSize() {}
		GroupIterator(Iterator it, difference_type groupSize) : _it(it), _groupSize(groupSize) {}
		GroupIterator(GroupIterator it, difference_type groupSize) 
			: _it(it._it), _groupSize(it._groupSize * groupSize) {}
		GroupIterator(const GroupIterator& other) : _it(other._it), _groupSize(other._groupSize) {}
		~GroupIterator() {}

		Iterator base() const { return _it; }
		difference_type getGroupSize() const { return _groupSize; }

		GroupIterator& operator=(const GroupIterator& other)
		{
			if (this != &other)
			{
				_it = other._it;
				_groupSize = other._groupSize;
			}
			return *this;
		}

		// グループの最後の要素（代表値）を返す
		reference operator*() const { return *(_it + _groupSize - 1); }

		// イテレータ操作
		GroupIterator& operator++()
		{
			std::advance(_it, _groupSize);
			return *this;
		}

		GroupIterator& operator+=(difference_type n)
		{
			std::advance(_it, n * _groupSize);
			return *this;
		}

		GroupIterator operator+(difference_type n) const
		{
			GroupIterator tmp(*this);
			std::advance(tmp._it, n * _groupSize);
			return tmp;
		}

		GroupIterator operator-(difference_type n) const
		{
			GroupIterator tmp(*this);
			std::advance(tmp._it, -n * _groupSize);
			return tmp;
		}

		difference_type operator-(const GroupIterator& other) const
		{
			return std::distance(other._it, _it) / _groupSize;
		}

		bool operator!=(const GroupIterator& other) const
		{
			return _it != other._it;
		}

		// グループ全体をスワップ
		void iter_swap(GroupIterator other)
		{
			for (difference_type i = 0; i < _groupSize; ++i)
				std::iter_swap(_it + i, other._it + i);
		}

		static bool compare(const GroupIterator& lhs, const GroupIterator& rhs)
		{
			return *lhs < *rhs;
		}

	private:
		Iterator _it;
		difference_type _groupSize;
	};

	// ヘルパー関数
	template<typename T, typename Compare>
	static void binaryInsertion(std::vector<T>& v, std::size_t endIndex,
								const T& value, Compare comp);

	template<typename Iterator>
	static void insertion(std::vector<GroupIterator<Iterator> >& sortedGroups,
						 std::vector<GroupIterator<Iterator> >& toBeInserted);

	template<typename Iterator>
	static void mergeInsertionSort(GroupIterator<Iterator> begin,
								   GroupIterator<Iterator> end);

public:
	// Orthodox Canonical Form
	PmergeMe();
	PmergeMe(const PmergeMe& other);
	PmergeMe& operator=(const PmergeMe& other);
	~PmergeMe();

	// Public sort methods
	template<typename T>
	static void sort(std::vector<T>& v)
	{
		GroupIterator<typename std::vector<T>::iterator> begin(v.begin(), 1);
		GroupIterator<typename std::vector<T>::iterator> end(v.end(), 1);
		mergeInsertionSort(begin, end);
	}

	template<typename T>
	static void sort(std::deque<T>& d)
	{
		GroupIterator<typename std::deque<T>::iterator> begin(d.begin(), 1);
		GroupIterator<typename std::deque<T>::iterator> end(d.end(), 1);
		mergeInsertionSort(begin, end);
	}
};

// テンプレート実装をインクルード
# include "PmergeMe.tpp"

#endif // PMERGEME_HPP
