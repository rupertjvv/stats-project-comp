# plot_rankings.R - Plots every group's score in the three competition rounds.
#
# Reads the posted rankings in rankings.csv and draws each round as stacked dots
# on the 0 to 100 score scale, with Group 80 picked out in blue:
#  - bins the scores so groups on the same score sit in one column
#  - labels Group 80's place in each round to the right of the plot
#  - saves the figure as rankings.png for the README
#
# Run from the project root: Rscript competition/plot_rankings.R
#
# Author: Rupert

library(ggplot2)

ranks <- read.csv("competition/rankings.csv")
width <- 2.5   # bin width in score points, narrow enough to keep the top groups apart

# stack the dots within each bin, with Group 80 on top so its label lines up
ranks$bin <- round(ranks$score / width)   # bins centred on multiples of 2.5, so a perfect 100 sits on 100
ranks <- ranks[order(ranks$round, ranks$bin, ranks$group_80), ]
ranks$x <- ranks$bin * width
ranks$y <- ave(ranks$score, ranks$round, ranks$bin, FUN = seq_along)

rounds <- c("1" = "Round 1, 25 September", "2" = "Round 2, 2 October", "3" = "Round 3, 9 October")
ranks$round <- factor(rounds[as.character(ranks$round)], levels = rounds)

ours <- ranks[ranks$group_80, ]
place <- c("1st", "2nd", "3rd")[ours$rank]
ours$label <- paste0("Group 80\n", place, " of ", table(ranks$round), ", ",
                     ifelse(ours$score == 100, "100", sprintf("%.1f", ours$score)))

p <- ggplot(ranks, aes(x, y)) +
  geom_point(data = ranks[!ranks$group_80, ], colour = "#c3c2b7", size = 2.4) +
  geom_point(data = ours, shape = 21, fill = "#2a78d6", colour = "#fcfcfb", stroke = 0.8, size = 3.6) +
  geom_text(data = ours, aes(label = label), x = 102, hjust = 0, vjust = 0.5, lineheight = 0.95,
            size = 3.3, colour = "#0b0b0b") +
  facet_wrap(~ round, ncol = 1) +
  scale_x_continuous(limits = c(0, 100), breaks = seq(0, 100, 20), expand = expansion(add = 1.5)) +
  scale_y_continuous(expand = expansion(add = c(0.8, 1.2))) +
  coord_cartesian(clip = "off") +
  labs(title = "S244 regression competition, all groups",
       subtitle = "Each dot is one group's score on the 300 test cars. Scores are capped at 100.",
       x = "Score", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(plot.background = element_rect(fill = "#fcfcfb", colour = NA),
        plot.title = element_text(colour = "#0b0b0b", face = "bold"),
        plot.subtitle = element_text(colour = "#52514e", margin = margin(b = 10)),
        strip.text = element_text(colour = "#52514e", hjust = 0, face = "bold"),
        axis.text.x = element_text(colour = "#898781"),
        axis.title.x = element_text(colour = "#52514e"),
        axis.text.y = element_blank(),
        panel.grid.major.y = element_blank(),
        panel.grid.minor = element_blank(),
        panel.grid.major.x = element_line(colour = "#e1e0d9", linewidth = 0.3),
        panel.spacing = unit(0.9, "lines"),
        plot.margin = margin(12, 95, 10, 12))   # room on the right for the labels

ggsave("competition/rankings.png", p, width = 8, height = 5.6, dpi = 200, bg = "#fcfcfb")
