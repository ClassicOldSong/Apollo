#include "../../src/video.h"

#include <gtest/gtest.h>

TEST(VideoPacketLifetimeTests, RetainsSessionAndReplacementData) {
  video::packet_raw_generic packet {{1}, 1, true};
  std::weak_ptr<int> session;
  {
    auto owner = std::make_shared<int>(42);
    session = owner;
    packet.channel_data = owner;

    std::string old_data = "old";
    std::string new_data = "new";
    packet.replacements.emplace_back(old_data, new_data);
  }

  ASSERT_FALSE(session.expired());
  ASSERT_EQ(packet.replacements.size(), 1);
  EXPECT_EQ(packet.replacements[0].old, "old");
  EXPECT_EQ(packet.replacements[0]._new, "new");

  packet.channel_data.reset();
  EXPECT_TRUE(session.expired());
}
