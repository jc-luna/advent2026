module Day01

using StaticArrays

export MakeFrequencyMap
export TopThreeCommons, LeastThreeCommons
export Solve

function MakeFrequencyMap(fname)
	freqs = Dict{UInt16, UInt16}()
	nums = parse.(UInt16, readlines(fname))
	
	for num in nums
		freq = get!(freqs, num, 1)
		freq += 1
		freqs[num] = freq
	end

	return freqs
end

function TopThreeCommons(freqMap::Dict{UInt16, UInt16})
	freqs = SizedArray{Tuple{3}, UInt16}(0, 0, 0)
	nums = SizedArray{Tuple{3}, UInt16}(0, 0, 0)

	for (num, freq) in pairs(freqMap)
		minFreqFind = findmin(freqs)

		if (freq > minFreqFind[1])
			idx = minFreqFind[2]
			freqs[idx] = freq
			nums[idx] = num
		end
	end

	return (nums, freqs)
end

function LeastThreeCommons(freqMap::Dict{UInt16, UInt16})
	freqs = SizedArray{Tuple{3}, UInt16}(0, 0, 0)
	nums = SizedArray{Tuple{3}, UInt16}(0, 0, 0)
	fillMe = 1

	for (num, freq) in pairs(freqMap)
		maxFreqFind = findmax(freqs)
		maxFreq = maxFreqFind[1]
		
		if (fillMe <= 3)
			freqs[fillMe] = freq
			nums[fillMe] = num
			fillMe += 1
		elseif (freq <= maxFreq)
			idx = maxFreqFind[2]
			freqs[idx] = freq
			nums[idx] = num
		end
	end

	return (nums, freqs)
end

function Product(arr)
	val = widen(arr[1])
	for i in range(2, size(arr)[1])
		val *= widen(arr[i])
	end

	return val
end

function Solve(fname)
	mapped = MakeFrequencyMap(fname)
	topCommon = TopThreeCommons(mapped)
	topProduct = Product(topCommon[1])
	leastCommon = LeastThreeCommons(mapped)
	leastProduct = Product(leastCommon[1])

	return (topProduct, leastProduct)
end
end # module Day01
