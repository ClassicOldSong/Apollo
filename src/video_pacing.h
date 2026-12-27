#pragma once

#include <chrono>
#include <cstddef>
#include <cstdint>

namespace stream {
  inline std::chrono::nanoseconds video_pacing_duration(std::size_t packet_count, std::size_t packet_size, std::uint64_t pacing_bps, std::size_t packets_per_ms) {
    if (!pacing_bps) {
      return std::chrono::nanoseconds {
        static_cast<std::chrono::nanoseconds::rep>(1000000 * packet_count / packets_per_ms)
      };
    }

    auto packet_time = std::chrono::duration<double>(packet_size * 8.0 / pacing_bps);
    return std::chrono::round<std::chrono::nanoseconds>(packet_time * packet_count);
  }
}
