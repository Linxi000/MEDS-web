---
permalink: /
layout: paper-home
title: "The Past Is Not Past: Memory-Enhanced Dynamic Reward Shaping"
author_profile: false
body_class: paper-landing
paper_authors: '<a href="https://AUTHOR_1_LINK_PLACEHOLDER">Yang Liu<sup>1,2,*</sup></a>, <a href="https://AUTHOR_2_LINK_PLACEHOLDER">Enxi Wang<sup>1,*</sup></a>, <a href="https://AUTHOR_3_LINK_PLACEHOLDER">Yufei Gao<sup>1,*</sup></a>, <a href="https://AUTHOR_4_LINK_PLACEHOLDER">Weixin Zhang<sup>1,*</sup></a>, <a href="https://AUTHOR_5_LINK_PLACEHOLDER">Bo Wang<sup>1</sup></a>, <a href="https://AUTHOR_6_LINK_PLACEHOLDER">Zhiyuan Zeng<sup>1</sup></a>, <a href="https://AUTHOR_7_LINK_PLACEHOLDER">Yikai Zhang<sup>1</sup></a>, <a href="https://github.com/WillQvQ">Yining Zheng<sup>1,2,&dagger;</sup></a>, <a href="https://xpqiu.github.io">Xipeng Qiu<sup>1,2,&dagger;</sup></a>'
paper_affiliation: '<sup>1</sup>Fudan University<br><sup>2</sup>Shanghai Innovation Institute<br><span class="paper-hero__notes"><sup>*</sup>Equal contribution &nbsp; <sup>&dagger;</sup>Corresponding authors</span>'
arxiv_url: "https://arxiv.org/abs/PLACEHOLDER"
code_url: "https://github.com/PLACEHOLDER_REPO"
demo_url: "https://example.com/PLACEHOLDER_DEMO"
pdf_url: "/files/PLACEHOLDER_PAPER.pdf"
redirect_from:
  - /about/
  - /about.html
---

<section id="overview" class="paper-section paper-section--intro">
  <p class="paper-lead">
    Reinforcement learning improves reasoning models, but it also tends to reinforce the same mistakes. As training progresses, the policy can collapse into a narrow error basin: different rollouts may look diverse on the surface while repeating the same underlying failure pattern. MEDS addresses this by giving the reward function a memory. It tracks recurring error modes across training, identifies them through lightweight logit-based clustering, and applies stronger penalties to the mistakes the model keeps revisiting.
  </p>

  <!-- <div class="paper-figure paper-figure--teaser">
    <div class="paper-figure__label">[FIGURE_PLACEHOLDER: teaser figure]</div>
    <p>A clean hero figure comparing repeated-error collapse in standard RL with broader exploration under MEDS.</p>
  </div> -->
</section>

<section id="problem" class="paper-section">
  <div class="paper-section__eyebrow">Problem</div>
  <h2>On-policy RL can reinforce the same mistake over and over.</h2>
  <p>
    On-policy optimization is designed to amplify rewarding behaviors, but in reasoning tasks it can also amplify recurrent failure modes. Once the policy drifts into a plausible but incorrect reasoning pattern, later updates may keep sampling slight variants of the same mistake. The result is poor exploration efficiency, wasted rollouts, and a model that becomes more confident inside the wrong behavioral basin.
  </p>
  <p>
    This is the core problem MEDS targets: not low randomness within a single batch, but repeated logical errors across training steps.
  </p>

  <figure class="paper-figure paper-figure--problem">
    <div class="paper-figure__label">Problem Illustration</div>
    <div class="paper-figure__media paper-figure__media--problem">
      <img src="/images/intro_new_top.png" alt="Problem illustration" loading="lazy" />
    </div>
    <figcaption>A two-panel timeline showing broad early exploration collapsing into a narrow repeated error mode.</figcaption>
  </figure>
</section>

<section id="observation" class="paper-section">
  <div class="paper-section__eyebrow">Observation</div>
  <h2>Different wrong answers often share the same latent reasoning pattern.</h2>
  <p>
    Different wrong rollouts often express the same underlying mistake. They may differ in wording, arithmetic details, or local steps, yet still reflect a shared reasoning trajectory such as misreading the setup, locking onto the wrong mathematical form, or repeating the same invalid assumption.
  </p>
  <p>
    MEDS starts from a practical observation: layer-wise logits already contain useful signals about these latent reasoning patterns. By reusing representations produced during the forward pass, we can compare responses at the level of internal behavior rather than surface text. That makes it possible to recognize when the model is revisiting an old error mode and to respond immediately during training.
  </p>

  <figure class="paper-figure paper-figure--observation">
    <div class="paper-figure__label">Observation Figure</div>
    <div class="paper-figure__media paper-figure__media--observation">
      <img src="/images/intro_new_bottom.png" alt="Observation figure" loading="lazy" />
    </div>
    <figcaption>A small schematic showing multiple different wrong rollouts mapped into one shared error cluster.</figcaption>
  </figure>
</section>

<section id="method-overview" class="paper-section">
  <div class="paper-section__eyebrow">Method Overview</div>
  <h2>MEDS adds memory to reward shaping.</h2>
  <p>
    MEDS adds a memory loop to standard RL training:
  </p>
  <ol>
    <li>Sample a rollout and evaluate its task reward.</li>
    <li>Extract a compact logic feature from layer-wise logits.</li>
    <li>Store incorrect rollouts in a per-prompt error memory.</li>
    <li>Cluster historical errors to identify recurring failure patterns.</li>
    <li>Penalize errors more strongly when they belong to a larger, more frequently repeated cluster.</li>
  </ol>
  <p>
    This turns reward shaping from a stateless score into a history-aware signal. The model is no longer only rewarded for being correct now; it is also discouraged from returning to the mistakes it has already made many times before.
  </p>

  <figure class="paper-figure paper-figure--method">
    <div class="paper-figure__label">Method Overview</div>
    <div class="paper-figure__media paper-figure__media--method">
      <img src="/images/main.png" alt="Method overview" loading="lazy" />
    </div>
    <figcaption>A simplified three-stage pipeline: logit feature extraction, memory-based clustering, and dynamic reward shaping.</figcaption>
  </figure>
</section>

<section id="method-details" class="paper-section">
  <div class="paper-section__eyebrow">Key Components</div>
  <h2>The method is simple in structure and lightweight in practice.</h2>

  <div class="paper-grid">
    <div class="paper-card">
      <h3>Logic Feature Extraction</h3>
      <p>
        MEDS reuses the model's own layer-wise logits as a compact representation of the reasoning trajectory. The paper finds that later layers are especially informative, so the method uses logits from the last 14 Transformer layers to form each rollout feature.
      </p>
    </div>
    <div class="paper-card">
      <h3>Online Error Memory</h3>
      <p>
        For each prompt, MEDS maintains a memory of incorrect historical rollouts. This lets the reward function access failure patterns that do not appear inside the current mini-batch alone.
      </p>
    </div>
    <div class="paper-card">
      <h3>Density-Based Clustering</h3>
      <p>
        MEDS applies HDBSCAN to the stored features. Larger clusters correspond to recurring error modes, while isolated outliers remain less penalized.
      </p>
    </div>
    <div class="paper-card">
      <h3>Dynamic Penalty</h3>
      <p>
        If a new incorrect rollout lands in a large error cluster, MEDS subtracts an additional penalty from its reward. Repeated failures are suppressed more aggressively than one-off mistakes.
      </p>
    </div>
  </div>

  <p>
    The method does not require a separate reward model for reasoning similarity. It reuses logits already produced during generation, adds modest clustering overhead, and preserves the standard RL training loop.
  </p>

  <figure class="paper-figure paper-figure--components">
    <div class="paper-figure__label">Key Components Panel</div>
    <div class="paper-figure__media paper-figure__media--components">
      <img src="/images/circuit_13.png" alt="Key components panel" loading="lazy" />
    </div>
    <figcaption>A compact card-style visual for feature extraction, memory, clustering, and penalty.</figcaption>
  </figure>
</section>

<section id="results" class="paper-section">
  <div class="paper-section__eyebrow">Results</div>
  <h2>MEDS improves both answer quality and search quality.</h2>
  <p>
    MEDS is evaluated on three base models, <code>Qwen3-1.7B</code>, <code>Qwen2.5-Math-7B</code>, and <code>Qwen3-8B</code>, using five math reasoning benchmarks: <code>AIME24</code>, <code>AMC23</code>, <code>MATH500</code>, <code>Minerva</code>, and <code>OlympiadBench</code>.
  </p>
  <p>
    Across all three models, MEDS achieves the best average overall performance. Relative to strong RL baselines such as DAPO, it improves both <code>Pass@1</code> and <code>Pass@128</code>, showing gains in single-sample accuracy and broader search quality.
  </p>
  <p>
    The strongest average result appears on <code>Qwen3-8B</code>, where MEDS reaches <code>66.72 Pass@1</code> and <code>84.61 Pass@128</code>, compared with DAPO at <code>63.11</code> and <code>80.24</code>. On <code>Qwen2.5-Math-7B</code>, MEDS improves the average from <code>55.61 / 82.85</code> to <code>56.47 / 84.00</code>. On <code>Qwen3-1.7B</code>, it improves the average from <code>46.60 / 80.29</code> to <code>52.49 / 81.76</code>.
  </p>
  <p>
    The gains are not limited to one operating point: pass@k curves show that MEDS remains competitive or better across a broad sampling budget from <code>k=1</code> to <code>k=128</code>.
  </p>

  <figure class="paper-figure paper-figure--table">
    <div class="paper-figure__label">Main Results</div>
    <div class="paper-table-wrap" role="region" aria-label="Main results table" tabindex="0">
      <table class="paper-table paper-table--results">
        <thead>
          <tr>
            <th rowspan="2">Model / Method</th>
            <th colspan="2">AIME24</th>
            <th colspan="2">AMC23</th>
            <th colspan="2">MATH500</th>
            <th colspan="2">Minerva</th>
            <th colspan="2">OlympiadBench</th>
            <th colspan="2">Average</th>
          </tr>
          <tr>
            <th>Pass@1</th>
            <th>Pass@128</th>
            <th>Pass@1</th>
            <th>Pass@128</th>
            <th>Pass@1</th>
            <th>Pass@128</th>
            <th>Pass@1</th>
            <th>Pass@128</th>
            <th>Pass@1</th>
            <th>Pass@128</th>
            <th>Pass@1</th>
            <th>Pass@128</th>
          </tr>
        </thead>
        <tbody>
          <tr class="paper-table__section">
            <th colspan="13">Qwen3-1.7B</th>
          </tr>
          <tr>
            <th>Base</th>
            <td>22.58</td>
            <td>66.67</td>
            <td>58.57</td>
            <td>87.50</td>
            <td>80.86</td>
            <td>95.20</td>
            <td>37.82</td>
            <td>63.60</td>
            <td>41.97</td>
            <td>64.15</td>
            <td>48.36</td>
            <td>75.42</td>
          </tr>
          <tr>
            <th>+GRPO</th>
            <td>18.20</td>
            <td>46.67</td>
            <td>51.58</td>
            <td>92.50</td>
            <td>79.58</td>
            <td>95.60</td>
            <td>38.62</td>
            <td>65.81</td>
            <td>40.19</td>
            <td>70.37</td>
            <td>45.63</td>
            <td>74.19</td>
          </tr>
          <tr>
            <th>+DAPO</th>
            <td>13.46</td>
            <td>63.33</td>
            <td>57.65</td>
            <td>95.00</td>
            <td>80.25</td>
            <td>96.60</td>
            <td>39.45</td>
            <td>69.49</td>
            <td>42.20</td>
            <td>77.04</td>
            <td>46.60</td>
            <td>80.29</td>
          </tr>
          <tr>
            <th>+GRPO w/ Entropy Adv</th>
            <td>12.50</td>
            <td>50.00</td>
            <td>51.80</td>
            <td>95.00</td>
            <td>78.72</td>
            <td>94.00</td>
            <td>38.91</td>
            <td>62.87</td>
            <td>38.47</td>
            <td>66.96</td>
            <td>44.08</td>
            <td>73.77</td>
          </tr>
          <tr class="paper-table__highlight">
            <th>+MEDS</th>
            <td>23.65</td>
            <td>70.00</td>
            <td>65.51</td>
            <td>95.00</td>
            <td>84.66</td>
            <td>97.40</td>
            <td>41.77</td>
            <td>68.75</td>
            <td>46.86</td>
            <td>77.63</td>
            <td>52.49</td>
            <td>81.76</td>
          </tr>

          <tr class="paper-table__section">
            <th colspan="13">Qwen2.5-Math-7B</th>
          </tr>
          <tr>
            <th>Base</th>
            <td>6.43</td>
            <td>56.67</td>
            <td>19.82</td>
            <td>92.50</td>
            <td>30.84</td>
            <td>96.00</td>
            <td>6.62</td>
            <td>63.24</td>
            <td>9.27</td>
            <td>70.07</td>
            <td>14.60</td>
            <td>75.70</td>
          </tr>
          <tr>
            <th>+GRPO</th>
            <td>23.85</td>
            <td>66.67</td>
            <td>70.08</td>
            <td>97.50</td>
            <td>84.10</td>
            <td>96.20</td>
            <td>39.07</td>
            <td>73.16</td>
            <td>42.57</td>
            <td>73.63</td>
            <td>51.93</td>
            <td>81.43</td>
          </tr>
          <tr>
            <th>+DAPO</th>
            <td>32.27</td>
            <td>70.00</td>
            <td>72.71</td>
            <td>97.50</td>
            <td>85.61</td>
            <td>96.00</td>
            <td>43.01</td>
            <td>75.74</td>
            <td>44.43</td>
            <td>75.00</td>
            <td>55.61</td>
            <td>82.85</td>
          </tr>
          <tr>
            <th>+GRPO w/ Entropy Adv</th>
            <td>29.74</td>
            <td>63.33</td>
            <td>70.64</td>
            <td>97.50</td>
            <td>84.50</td>
            <td>96.20</td>
            <td>40.68</td>
            <td>70.96</td>
            <td>42.57</td>
            <td>73.63</td>
            <td>53.63</td>
            <td>80.32</td>
          </tr>
          <tr class="paper-table__highlight">
            <th>+MEDS</th>
            <td>34.32</td>
            <td>76.67</td>
            <td>74.38</td>
            <td>97.50</td>
            <td>86.33</td>
            <td>96.00</td>
            <td>42.51</td>
            <td>74.26</td>
            <td>44.80</td>
            <td>75.56</td>
            <td>56.47</td>
            <td>84.00</td>
          </tr>

          <tr class="paper-table__section">
            <th colspan="13">Qwen3-8B</th>
          </tr>
          <tr>
            <th>Base</th>
            <td>34.51</td>
            <td>70.00</td>
            <td>65.72</td>
            <td>90.00</td>
            <td>83.62</td>
            <td>95.40</td>
            <td>40.90</td>
            <td>61.03</td>
            <td>44.69</td>
            <td>61.63</td>
            <td>53.89</td>
            <td>75.61</td>
          </tr>
          <tr>
            <th>+GRPO</th>
            <td>22.45</td>
            <td>70.00</td>
            <td>58.79</td>
            <td>90.00</td>
            <td>82.38</td>
            <td>95.40</td>
            <td>44.07</td>
            <td>64.71</td>
            <td>44.22</td>
            <td>69.78</td>
            <td>50.38</td>
            <td>77.98</td>
          </tr>
          <tr>
            <th>+DAPO</th>
            <td>45.42</td>
            <td>73.33</td>
            <td>81.37</td>
            <td>95.00</td>
            <td>89.18</td>
            <td>96.60</td>
            <td>46.82</td>
            <td>65.44</td>
            <td>52.77</td>
            <td>70.81</td>
            <td>63.11</td>
            <td>80.24</td>
          </tr>
          <tr>
            <th>+GRPO w/ Entropy Adv</th>
            <td>27.32</td>
            <td>63.33</td>
            <td>65.49</td>
            <td>92.50</td>
            <td>85.89</td>
            <td>96.00</td>
            <td>45.32</td>
            <td>65.44</td>
            <td>49.92</td>
            <td>70.67</td>
            <td>54.79</td>
            <td>77.59</td>
          </tr>
          <tr class="paper-table__highlight">
            <th>+MEDS</th>
            <td>45.78</td>
            <td>76.67</td>
            <td>82.62</td>
            <td>97.50</td>
            <td>92.51</td>
            <td>98.20</td>
            <td>51.58</td>
            <td>68.02</td>
            <td>61.12</td>
            <td>82.67</td>
            <td>66.72</td>
            <td>84.61</td>
          </tr>
        </tbody>
      </table>
    </div>
    <figcaption>A condensed table summarizing benchmark-wide <code>Pass@1</code> and <code>Pass@128</code> across the three backbone models.</figcaption>

  </figure>

  <figure class="paper-figure paper-figure--passk">
    <div class="paper-figure__label">Pass@k Curves</div>
    <div class="paper-figure__media paper-figure__media--passk">
      <img src="/images/passk_plot_v2.png" alt="Pass at k curves" loading="lazy" />
    </div>
    <figcaption>A cleaned-up multi-panel line chart showing performance across different sampling budgets.</figcaption>
  </figure>
</section>

<section id="analysis" class="paper-section">
  <div class="paper-section__eyebrow">Analysis</div>
  <h2>Why it works: the reward remembers repeated failure modes.</h2>
  <p>
    MEDS works because it changes what the reward function remembers. Standard reward shaping only reacts to the current rollout. MEDS also asks whether the current error is new, or whether it is part of a failure pattern the policy has already been reinforcing.
  </p>
  <p>
    The analysis supports this mechanism from three angles. First, MEDS increases exploration diversity: the paper reports higher Within-Step Diversity and Across-Step Diversity than the DAPO baseline. Second, the internal representation becomes less concentrated around a single dominant error direction: a lower Top-1 Eigen Ratio suggests a broader spread in representational space rather than collapse into one repeated mistake pattern. Third, the clustering signal is meaningful: in a large-scale comparison against LLM-based error annotations, logit-based clustering reaches <code>61.2%</code> agreement for the best feature construction.
  </p>
  <p>
    Better clustering quality also correlates with better downstream performance, supporting the central design choice of using logits as a practical proxy for reasoning similarity.
  </p>

  <figure class="paper-figure paper-figure--analysis">
    <div class="paper-figure__label">Analysis Visualization</div>
    <div class="paper-figure__media paper-figure__media--analysis">
      <img src="/images/cu_top1_eigen_ratio_compare_wrong.png" alt="Analysis visualization" loading="lazy" />
    </div>
    <figcaption>A compact diversity or eigenspectrum view showing reduced collapse into a single dominant error direction.</figcaption>
  </figure>

  <figure class="paper-figure paper-figure--table">
    <div class="paper-figure__label">Clustering Quality</div>
    <div class="paper-table-wrap" role="region" aria-label="Clustering quality ablation table" tabindex="0">
      <table class="paper-table paper-table--ablation">
        <thead>
          <tr>
            <th rowspan="2">Method</th>
            <th colspan="2">AIME24</th>
            <th colspan="2">AMC</th>
            <th colspan="2">MATH500</th>
            <th colspan="2">Minerva</th>
            <th colspan="2">OlympiadBench</th>
            <th colspan="2">Average</th>
          </tr>
          <tr>
            <th>Pass@1</th>
            <th>Pass@128</th>
            <th>Pass@1</th>
            <th>Pass@128</th>
            <th>Pass@1</th>
            <th>Pass@128</th>
            <th>Pass@1</th>
            <th>Pass@128</th>
            <th>Pass@1</th>
            <th>Pass@128</th>
            <th>Pass@1</th>
            <th>Pass@128</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <th>DAPO</th>
            <td>32.27</td>
            <td>70.00</td>
            <td>72.71</td>
            <td>97.50</td>
            <td>85.61</td>
            <td>96.00</td>
            <td>43.01</td>
            <td>75.74</td>
            <td>44.43</td>
            <td>75.00</td>
            <td>55.61</td>
            <td>82.85</td>
          </tr>
          <tr>
            <th>MEDS-single cluster</th>
            <td>29.70</td>
            <td>70.00</td>
            <td>73.60</td>
            <td>100.00</td>
            <td>86.60</td>
            <td>96.80</td>
            <td>41.20</td>
            <td>71.69</td>
            <td>44.60</td>
            <td>74.52</td>
            <td>55.14</td>
            <td>82.60</td>
          </tr>
          <tr>
            <th>MEDS-28-diff</th>
            <td>31.88</td>
            <td>70.00</td>
            <td>72.34</td>
            <td>97.50</td>
            <td>85.80</td>
            <td>96.00</td>
            <td>43.38</td>
            <td>73.53</td>
            <td>45.48</td>
            <td>74.37</td>
            <td>55.78</td>
            <td>82.28</td>
          </tr>
          <tr>
            <th>MEDS-14-diff</th>
            <td>32.40</td>
            <td>73.33</td>
            <td>71.64</td>
            <td>100.00</td>
            <td>86.40</td>
            <td>96.60</td>
            <td>43.01</td>
            <td>72.43</td>
            <td>44.15</td>
            <td>74.52</td>
            <td>55.52</td>
            <td>83.38</td>
          </tr>
          <tr>
            <th>MEDS-28</th>
            <td>35.63</td>
            <td>70.00</td>
            <td>73.13</td>
            <td>97.50</td>
            <td>86.20</td>
            <td>96.40</td>
            <td>41.90</td>
            <td>73.16</td>
            <td>44.00</td>
            <td>73.78</td>
            <td>56.17</td>
            <td>82.17</td>
          </tr>
          <tr class="paper-table__highlight">
            <th>MEDS-14</th>
            <td>34.32</td>
            <td>76.67</td>
            <td>74.38</td>
            <td>97.50</td>
            <td>86.33</td>
            <td>96.00</td>
            <td>42.51</td>
            <td>74.26</td>
            <td>44.80</td>
            <td>75.56</td>
            <td>56.47</td>
            <td>84.00</td>
          </tr>
        </tbody>
      </table>
    </div>
    <figcaption>Ablation over clustering feature constructions on <code>Qwen2.5-Math-7B</code>, highlighting the last-14-layer feature choice.</figcaption>
  </figure>
</section>

<section id="citation" class="paper-section">
  <div class="paper-section__eyebrow">Citation</div>
  <h2>Cite this work</h2>
  <p>
    If you find this work useful, please cite:
  </p>
  <pre><code>@article{needs_confirmation_2026_meds,
  title   = {The Past Is Not Past: Memory-Enhanced Dynamic Reward Shaping},
  author  = {[Author list needs confirmation]},
  journal = {[Venue or arXiv needs confirmation]},
  year    = {2026}
}</code></pre>

  <div class="paper-note">
    <strong>Pending placeholders:</strong> arXiv link, GitHub repo, demo link, final author ordering, affiliations, final figures, captions, teaser image, BibTeX, dataset/checkpoint/video links.
  </div>
</section>
