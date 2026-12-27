#include "../../src/video_pacing.h"

#include <gtest/gtest.h>

TEST(VideoPacingTests, PreservesDefaultPacketTiming) {
  EXPECT_EQ(stream::video_pacing_duration(53, 1392, 0, 71), std::chrono::nanoseconds {746478});
}

TEST(VideoPacingTests, UsesConfiguredRateWithoutMillisecondRounding) {
  EXPECT_EQ(stream::video_pacing_duration(0, 1392, 90000000, 71), std::chrono::nanoseconds {0});
  EXPECT_EQ(stream::video_pacing_duration(90, 1392, 90000000, 71), std::chrono::nanoseconds {11136000});
}
